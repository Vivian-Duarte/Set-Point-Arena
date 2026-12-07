from datetime import time, timedelta

from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase
from ..models import Agendamento, Quadra


User = get_user_model()


class QuadraAPITestCase(APITestCase):
    def setUp(self):
        self.quadra_ativa = Quadra.objects.create(
            nome="Quadra 1",
            tipo_piso="Saibro",
            valor_hora="80.00",
            ativa=True,
        )
        self.quadra_inativa = Quadra.objects.create(
            nome="Quadra 2",
            tipo_piso="Rápida",
            valor_hora="90.00",
            ativa=False,
        )
        self.url_list = reverse("quadra-list")

    def test_listar_apenas_quadras_ativas_publicamente(self):
        response = self.client.get(self.url_list)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)
        self.assertEqual(response.data[0]["nome"], "Quadra 1")

    def test_criar_quadra_exige_autenticacao(self):
        payload = {
            "nome": "Quadra 3",
            "tipo_piso": "Saibro",
            "valor_hora": "100.00",
            "ativa": True,
        }
        # Sem login deve bloquear
        response_anon = self.client.post(self.url_list, payload, format="json")
        self.assertEqual(response_anon.status_code, status.HTTP_401_UNAUTHORIZED)

        # Com login do proprietário deve permitir
        user = User.objects.create_user(username="dono", password="senha123", is_staff=True)
        self.client.force_authenticate(user=user)
        response_auth = self.client.post(self.url_list, payload, format="json")
        self.assertEqual(response_auth.status_code, status.HTTP_201_CREATED)


class AgendamentoAPITestCase(APITestCase):
    def setUp(self):
        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="85.00",
            ativa=True,
        )
        self.data_reserva = timezone.localdate() + timedelta(days=1)
        self.url_list = reverse("agendamento-list")

    def _payload(self, horario="15:00:00", telefone="31999990000"):
        return {
            "quadra": self.quadra.id,
            "nome_cliente": "João Silva",
            "telefone_cliente": telefone,
            "data": self.data_reserva.isoformat(),
            "horario_inicio": horario,
        }

    def test_criar_agendamento_sucesso(self):
        response = self.client.post(self.url_list, self._payload(), format="json")
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data["status"], Agendamento.Status.CONFIRMADO)

    def test_bloquear_conflito_horario(self):
        primeira = self.client.post(
            self.url_list,
            self._payload("15:00:00", "31999990001"),
            format="json",
        )
        self.assertEqual(primeira.status_code, status.HTTP_201_CREATED)

        response = self.client.post(
            self.url_list,
            self._payload("15:00:00", "31999990002"),
            format="json",
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_limite_dois_agendamentos_por_dia_por_telefone(self):
        primeira = self.client.post(
            self.url_list,
            self._payload("08:00:00", "31999990000"),
            format="json",
        )

        segunda = self.client.post(
            self.url_list,
            self._payload("09:30:00", "(31) 99999-0000"),
            format="json",
        )

        terceira = self.client.post(
            self.url_list,
            self._payload("15:00:00", "31 99999-0000"),
            format="json",
        )

        self.assertEqual(primeira.status_code, status.HTTP_201_CREATED)
        self.assertEqual(segunda.status_code, status.HTTP_201_CREATED)
        self.assertEqual(terceira.status_code, status.HTTP_400_BAD_REQUEST)

        reservas = Agendamento.objects.filter(
            telefone_cliente="31999990000",
            data=self.data_reserva,
            status__in=[
                Agendamento.Status.PENDENTE,
                Agendamento.Status.CONFIRMADO,
            ],
        ).order_by("slot_diario")

        self.assertEqual(reservas.count(), 2)

        self.assertEqual(
            list(reservas.values_list("slot_diario", flat=True)),
            [1, 2],
        )

    def test_cancelamento_libera_slot_para_mesmo_cliente(self):
        telefone = "31999990000"

        primeira = self.client.post(
            self.url_list,
            self._payload("08:00:00", telefone),
            format="json",
        )

        segunda = self.client.post(
            self.url_list,
            self._payload("09:30:00", telefone),
            format="json",
        )

        self.assertEqual(primeira.status_code, status.HTTP_201_CREATED)
        self.assertEqual(segunda.status_code, status.HTTP_201_CREATED)

        url_cancelar = reverse(
            "agendamento-cancelar",
            args=[primeira.data["id"]],
        )

        usuario = User.objects.create_user(
            username="proprietario_cancelamento",
            password="Senha@123",
            is_staff=True,
        )
        self.client.force_authenticate(user=usuario)

        cancelamento = self.client.post(url_cancelar)

        self.assertEqual(
            cancelamento.status_code,
            status.HTTP_200_OK,
        )

        # A nova reserva deve ser permitida sem autenticação.
        self.client.force_authenticate(user=None)

        terceira = self.client.post(
            self.url_list,
            self._payload("15:00:00", telefone),
            format="json",
        )

        self.assertEqual(
            terceira.status_code,
            status.HTTP_201_CREATED,
        )

        reserva_terceira = Agendamento.objects.get(
            pk=terceira.data["id"]
        )

        self.assertEqual(reserva_terceira.slot_diario, 1)

        reserva_primeira = Agendamento.objects.get(
            pk=primeira.data["id"]
        )

        self.assertEqual(
            reserva_primeira.status,
            Agendamento.Status.CANCELADO,
        )
        self.assertIsNotNone(reserva_primeira.cancelado_em)

        reserva_segunda = Agendamento.objects.get(pk=segunda.data["id"])
        self.assertEqual(
            reserva_segunda.status,
            Agendamento.Status.CONFIRMADO,
        )

    def test_reserva_pendente_antiga_continua_ocupando_slot(self):
        telefone = "31999990000"

        reserva_antiga = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="João Silva",
            telefone_cliente=telefone,
            data=self.data_reserva,
            horario_inicio=time(8, 0),
            status=Agendamento.Status.PENDENTE,
            slot_diario=1,
        )

        # Simula uma reserva antiga, criada há mais de 10 minutos.
        Agendamento.objects.filter(
            pk=reserva_antiga.pk
        ).update(
            criado_em=timezone.now() - timedelta(minutes=11)
        )

        nova_reserva = self.client.post(
            self.url_list,
            self._payload("09:30:00", telefone),
            format="json",
        )

        self.assertEqual(
            nova_reserva.status_code,
            status.HTTP_201_CREATED,
        )

        reserva_antiga.refresh_from_db()

        # A reserva antiga não deve expirar automaticamente.
        self.assertEqual(
            reserva_antiga.status,
            Agendamento.Status.PENDENTE,
        )

        reserva_nova = Agendamento.objects.get(
            pk=nova_reserva.data["id"]
        )

        # O segundo agendamento deve ocupar o segundo slot.
        self.assertEqual(reserva_nova.slot_diario, 2)

        self.assertEqual(
            reserva_nova.status,
            Agendamento.Status.CONFIRMADO,
        )

    def test_banco_impede_reutilizacao_de_slot_ativo(self):
        telefone = "31999990000"

        Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="João Silva",
            telefone_cliente=telefone,
            data=self.data_reserva,
            horario_inicio=time(8, 0),
            status=Agendamento.Status.CONFIRMADO,
            slot_diario=1,
        )

        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                Agendamento.objects.create(
                    quadra=self.quadra,
                    nome_cliente="João Silva",
                    telefone_cliente=telefone,
                    data=self.data_reserva,
                    horario_inicio=time(9, 30),
                    status=Agendamento.Status.CONFIRMADO,
                    slot_diario=1,
                )

    def test_banco_rejeita_slot_diario_invalido(self):
        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                Agendamento.objects.create(
                    quadra=self.quadra,
                    nome_cliente="João Silva",
                    telefone_cliente="31999990001",
                    data=self.data_reserva,
                    horario_inicio=time(8, 0),
                    status=Agendamento.Status.CONFIRMADO,
                    slot_diario=3,
                )

    def test_cancelar_agendamento_libera_horario(self):
        agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Ana Silva",
            telefone_cliente="31966665555",
            data=self.data_reserva,
            horario_inicio=time(17, 0),
            status=Agendamento.Status.CONFIRMADO,
        )
        usuario = User.objects.create_user(
            username="proprietario_cancelamento",
            password="Senha@123",
            is_staff=True,
        )
        self.client.force_authenticate(user=usuario)

        url_cancelar = reverse("agendamento-cancelar", args=[agendamento.id])
        response = self.client.post(url_cancelar)

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data["status"], Agendamento.Status.CANCELADO)
        self.assertIsNotNone(response.data["cancelado_em"])

        agendamento.refresh_from_db()
        self.assertEqual(agendamento.status, Agendamento.Status.CANCELADO)
        self.assertIsNotNone(agendamento.cancelado_em)

        # Outro cliente, sem autenticação, deve conseguir reservar o horário.
        self.client.force_authenticate(user=None)

        nova_reserva = self.client.post(
            self.url_list,
            self._payload("17:00:00", "31955554444"),
            format="json",
        )
        self.assertEqual(nova_reserva.status_code, status.HTTP_201_CREATED)


class RequisitosFinaisTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            username="proprietario",
            email="dono@quadras.com",
            password="Senha@123",
            is_staff=True,
        )
        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora=100.00,
            ativa=True,
        )

    def test_hu1_rejeita_senha_fraca_e_lista_criterios(self):
        response = self.client.post(
            "/api/auth/recuperar-senha/",
            {"email": "dono@quadras.com", "nova_senha": "abc"},
            format="json",
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn("nova_senha", response.data)
        self.assertGreaterEqual(len(response.data["nova_senha"]), 3)

    def test_hu1_altera_senha_nega_antiga_e_aceita_nova(self):
        response = self.client.post(
            "/api/auth/recuperar-senha/",
            {"email": "dono@quadras.com", "nova_senha": "Nova@2026"},
            format="json",
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)

        login_antigo = self.client.post(
            "/api/auth/login/",
            {"username": "proprietario", "password": "Senha@123"},
            format="json",
        )
        self.assertEqual(login_antigo.status_code, status.HTTP_400_BAD_REQUEST)

        login_novo = self.client.post(
            "/api/auth/login/",
            {"username": "proprietario", "password": "Nova@2026"},
            format="json",
        )
        self.assertEqual(login_novo.status_code, status.HTTP_200_OK)
        self.assertIn("token", login_novo.data)

    def test_bloqueia_criacao_de_agendamento_em_data_passada(self):
        ontem = timezone.localdate() - timedelta(days=1)
        response = self.client.post(
            "/api/agendamentos/",
            {
                "quadra": self.quadra.id,
                "nome_cliente": "Cliente Teste",
                "telefone_cliente": "31999999999",
                "data": ontem.isoformat(),
                "horario_inicio": "15:00:00",
            },
            format="json",
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn("data", response.data)

    def test_hu3_bloqueia_alteracao_de_agendamento_passado(self):
        ontem = timezone.localdate() - timedelta(days=1)
        agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente Passado",
            telefone_cliente="31988887777",
            data=ontem,
            horario_inicio="10:00:00",
            status="CONFIRMADO",
        )

        self.client.force_authenticate(user=self.user)

        resp_cancelar = self.client.post(
            f"/api/agendamentos/{agendamento.id}/cancelar/"
        )
        self.assertEqual(
            resp_cancelar.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

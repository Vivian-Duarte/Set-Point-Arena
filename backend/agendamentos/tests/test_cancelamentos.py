
from datetime import timedelta, time

from django.contrib.auth import get_user_model
from django.utils import timezone
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from ..models import Agendamento, Quadra


User = get_user_model()


class CancelamentoAPITestCase(APITestCase):

    def setUp(self):
        self.proprietario = User.objects.create_user(
            username="proprietario",
            password="Senha@123",
            is_staff=True,
        )

        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="80.00",
            ativa=True,
        )

        self.agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Ana Silva",
            telefone_cliente="31999990000",
            data=timezone.localdate() + timedelta(days=1),
            horario_inicio=time(10, 0),
            status=Agendamento.Status.CONFIRMADO,
        )

        self.url = reverse(
            "agendamento-cancelar",
            args=[self.agendamento.id],
        )

    def test_cancelar_agendamento_com_proprietario(self):
        self.client.force_authenticate(
            user=self.proprietario
        )

        response = self.client.post(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(
            response.data["status"],
            Agendamento.Status.CANCELADO,
        )

    def test_cancelar_agendamento_registra_data_hora(self):
        self.client.force_authenticate(
            user=self.proprietario
        )

        response = self.client.post(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertIsNotNone(
            response.data["cancelado_em"]
        )

    def test_cancelar_agendamento_inexistente(self):
        url = reverse(
            "agendamento-cancelar",
            args=[99999],
        )

        response = self.client.post(
            url,
            {"telefone_cliente": "31999990000"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_impedir_cancelamento_duplo(self):
        self.client.force_authenticate(
            user=self.proprietario
        )

        primeira = self.client.post(self.url)
        segunda = self.client.post(self.url)

        self.assertEqual(
            primeira.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(
            segunda.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_cancelamento_nao_sobrescreve_registro_ja_cancelado(self):
        from unittest.mock import patch
        from ..views import AgendamentoViewSet

        cancelado_em_original = timezone.now() - timedelta(seconds=5)

        self.client.force_authenticate(
            user=self.proprietario
        )

        def simular_cancelamento_concorrente(agendamento):
            Agendamento.objects.filter(
                pk=agendamento.pk,
            ).update(
                status=Agendamento.Status.CANCELADO,
                cancelado_em=cancelado_em_original,
            )

            return None

        with patch.object(
            AgendamentoViewSet,
            "_verificar_data_passada",
            side_effect=simular_cancelamento_concorrente,
        ):
            response = self.client.post(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CANCELADO,
        )

        self.assertEqual(
            self.agendamento.cancelado_em,
            cancelado_em_original,
        )

    def test_impedir_cancelamento_de_agendamento_passado(self):
        agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente Antigo",
            telefone_cliente="31988887777",
            data=timezone.localdate() - timedelta(days=1),
            horario_inicio=time(10, 0),
            status=Agendamento.Status.CONFIRMADO,
        )

        self.client.force_authenticate(
            user=self.proprietario
        )

        url = reverse(
            "agendamento-cancelar",
            args=[agendamento.id],
        )

        response = self.client.post(url)

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_cliente_nao_deve_cancelar_sem_telefone(self):
        response = self.client.post(
            self.url,
            {},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CONFIRMADO,
        )

        self.assertIsNone(self.agendamento.cancelado_em)

    def test_cliente_nao_deve_cancelar_com_telefone_incorreto(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "31988887777"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CONFIRMADO,
        )

        self.assertIsNone(self.agendamento.cancelado_em)

    def test_cliente_nao_deve_cancelar_com_telefone_invalido(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "123"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CONFIRMADO,
        )

    def test_cliente_pode_cancelar_com_telefone_correto(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "31999990000"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CANCELADO,
        )

        self.assertIsNotNone(self.agendamento.cancelado_em)

    def test_cliente_pode_cancelar_com_telefone_formatado(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "(31) 99999-0000"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CANCELADO,
        )

    def test_cancelamento_libera_horario_para_nova_reserva(self):
        self.client.force_authenticate(
            user=self.proprietario
        )

        response = self.client.post(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.client.force_authenticate(user=None)

        nova_reserva = self.client.post(
            reverse("agendamento-list"),
            {
                "quadra": self.quadra.id,
                "nome_cliente": "Outro Cliente",
                "telefone_cliente": "31977776666",
                "data": self.agendamento.data.isoformat(),
                "horario_inicio": "10:00:00",
            },
            format="json",
        )

        self.assertEqual(
            nova_reserva.status_code,
            status.HTTP_201_CREATED,
        )

    def test_cancelamento_libera_slot_diario_do_cliente(self):
        telefone = "31955554444"

        primeira = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente",
            telefone_cliente=telefone,
            data=self.agendamento.data,
            horario_inicio=time(14, 0),
            status=Agendamento.Status.CONFIRMADO,
            slot_diario=1,
        )

        segunda = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente",
            telefone_cliente=telefone,
            data=self.agendamento.data,
            horario_inicio=time(15, 0),
            status=Agendamento.Status.CONFIRMADO,
            slot_diario=2,
        )

        self.client.force_authenticate(
            user=self.proprietario
        )

        url = reverse(
            "agendamento-cancelar",
            args=[primeira.id],
        )

        response = self.client.post(url)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.client.force_authenticate(user=None)

        nova = self.client.post(
            reverse("agendamento-list"),
            {
                "quadra": self.quadra.id,
                "nome_cliente": "Cliente",
                "telefone_cliente": telefone,
                "data": self.agendamento.data.isoformat(),
                "horario_inicio": "16:00:00",
            },
            format="json",
        )

        self.assertEqual(
            nova.status_code,
            status.HTTP_201_CREATED,
        )

        reserva = Agendamento.objects.get(
            pk=nova.data["id"]
        )

        self.assertEqual(reserva.slot_diario, 1)
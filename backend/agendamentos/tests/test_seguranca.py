
from datetime import timedelta

from django.contrib.auth import get_user_model
from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase

from ..models import Agendamento, Quadra


User = get_user_model()


class SegurancaAPITestCase(APITestCase):

    def setUp(self):
        self.proprietario = User.objects.create_user(
            username="proprietario",
            password="Senha@123",
            is_staff=True,
        )

        self.usuario = User.objects.create_user(
            username="cliente",
            password="Senha@123",
        )

        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="80.00",
            ativa=True,
        )

        self.agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente Privado",
            telefone_cliente="31999990000",
            data=timezone.localdate() + timedelta(days=1),
            horario_inicio="10:00",
            status=Agendamento.Status.CONFIRMADO,
        )

    def test_usuario_comum_nao_consulta_lista_de_agendamentos(self):
        self.client.force_authenticate(user=self.usuario)

        response = self.client.get(
            reverse("agendamento-list")
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )

    def test_usuario_anonimo_nao_consulta_lista_de_agendamentos(self):
        response = self.client.get(
            reverse("agendamento-list")
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

    def test_usuario_comum_nao_edita_agendamento(self):
        self.client.force_authenticate(user=self.usuario)

        url = reverse(
            "agendamento-detail",
            args=[self.agendamento.id],
        )

        response = self.client.patch(
            url,
            {"nome_cliente": "Nome Alterado"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )

    def test_usuario_comum_nao_exclui_agendamento(self):
        self.client.force_authenticate(user=self.usuario)

        url = reverse(
            "agendamento-detail",
            args=[self.agendamento.id],
        )

        response = self.client.delete(url)

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )

    def test_status_nao_pode_ser_alterado_pelo_cliente(self):
        self.client.force_authenticate(user=None)

        response = self.client.post(
            reverse("agendamento-list"),
            {
                "quadra": self.quadra.id,
                "nome_cliente": "Novo Cliente",
                "telefone_cliente": "31988887777",
                "data": (
                    timezone.localdate() + timedelta(days=2)
                ).isoformat(),
                "horario_inicio": "17:00",
                "status": "CANCELADO",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            response.data["status"],
            Agendamento.Status.CONFIRMADO,
        )

    def test_usuario_comum_nao_cadastra_quadra(self):
        self.client.force_authenticate(user=self.usuario)

        response = self.client.post(
            reverse("quadra-list"),
            {
                "nome": "Quadra Indevida",
                "tipo_piso": "Saibro",
                "valor_hora": "80.00",
                "ativa": True,
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )

    def test_resposta_nao_expoe_senha_do_usuario(self):
        response = self.client.post(
            reverse("api-login"),
            {
                "username": "proprietario",
                "password": "Senha@123",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertNotIn("password", response.data)
        self.assertNotIn("Senha@123", str(response.data))
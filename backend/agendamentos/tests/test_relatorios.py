
from datetime import timedelta, time

from django.contrib.auth import get_user_model
from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase

from ..models import Agendamento, Quadra


User = get_user_model()


class RelatoriosAPITestCase(APITestCase):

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

        hoje = timezone.localdate()

        self.data1 = hoje + timedelta(days=1)
        self.data2 = hoje + timedelta(days=2)
        self.data3 = hoje + timedelta(days=3)

        self.agendamento1 = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Ana",
            telefone_cliente="31911111111",
            data=self.data1,
            horario_inicio=time(8, 0),
        )

        self.agendamento2 = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Bruno",
            telefone_cliente="31922222222",
            data=self.data2,
            horario_inicio=time(9, 0),
        )

        self.agendamento3 = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Carlos",
            telefone_cliente="31933333333",
            data=self.data3,
            horario_inicio=time(10, 0),
        )

        self.url = reverse("agendamento-list")

        self.client.force_authenticate(
            user=self.proprietario
        )

    def test_consultar_todos_agendamentos(self):
        response = self.client.get(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(len(response.data), 3)

    def test_consultar_agendamento_por_data(self):
        response = self.client.get(
            self.url,
            {"data": self.data1.isoformat()},
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(len(response.data), 1)

        self.assertEqual(
            response.data[0]["nome_cliente"],
            "Ana",
        )

    def test_consultar_agendamentos_por_periodo(self):
        response = self.client.get(
            self.url,
            {
                "data_inicio": self.data1.isoformat(),
                "data_fim": self.data2.isoformat(),
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(len(response.data), 2)

    def test_periodo_inclui_data_inicial_e_final(self):
        response = self.client.get(
            self.url,
            {
                "data_inicio": self.data1.isoformat(),
                "data_fim": self.data2.isoformat(),
            },
        )

        datas = [
            item["data"]
            for item in response.data
        ]

        self.assertIn(self.data1.isoformat(), datas)
        self.assertIn(self.data2.isoformat(), datas)

    def test_consultar_periodo_sem_agendamentos(self):
        data_inicio = self.data3 + timedelta(days=5)
        data_fim = self.data3 + timedelta(days=10)

        response = self.client.get(
            self.url,
            {
                "data_inicio": data_inicio.isoformat(),
                "data_fim": data_fim.isoformat(),
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(len(response.data), 0)

    def test_consultar_sem_autenticacao(self):
        self.client.force_authenticate(user=None)

        response = self.client.get(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

    def test_consultar_com_usuario_comum(self):
        usuario = User.objects.create_user(
            username="cliente",
            password="Senha@123",
        )

        self.client.force_authenticate(user=usuario)

        response = self.client.get(self.url)

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )
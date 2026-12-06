from datetime import time, timedelta

from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase

from ..models import Agendamento, Quadra


class ConsultaReservaAPITestCase(APITestCase):

    def setUp(self):
        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="120.00",
            ativa=True,
        )

        self.agendamento = Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Maria Souza",
            telefone_cliente="31999998888",
            data=timezone.localdate() + timedelta(days=1),
            horario_inicio=time(10, 0),
            status=Agendamento.Status.CONFIRMADO,
        )

        self.url = reverse(
            "agendamento-consultar-status",
            args=[self.agendamento.id],
        )

    def test_consultar_reserva_com_telefone_correto(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "31999998888"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(
            response.data,
            {
                "id": self.agendamento.id,
                "status": Agendamento.Status.CONFIRMADO,
            },
        )

    def test_consultar_reserva_com_telefone_formatado(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "(31) 99999-8888"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

    def test_rejeitar_consulta_sem_telefone(self):
        response = self.client.post(
            self.url,
            {},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_rejeitar_consulta_com_telefone_incorreto(self):
        response = self.client.post(
            self.url,
            {"telefone_cliente": "31988887777"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_consultar_reserva_cancelada(self):
        self.agendamento.status = Agendamento.Status.CANCELADO
        self.agendamento.cancelado_em = timezone.now()
        self.agendamento.save(
            update_fields=["status", "cancelado_em"],
        )

        response = self.client.post(
            self.url,
            {"telefone_cliente": "31999998888"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(
            response.data["status"],
            Agendamento.Status.CANCELADO,
        )

    def test_consultar_reserva_inexistente(self):
        url = reverse(
            "agendamento-consultar-status",
            args=[999999],
        )

        response = self.client.post(
            url,
            {"telefone_cliente": "31999998888"},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_consulta_nao_altera_agendamento(self):
        self.client.post(
            self.url,
            {"telefone_cliente": "31999998888"},
            format="json",
        )

        self.agendamento.refresh_from_db()

        self.assertEqual(
            self.agendamento.status,
            Agendamento.Status.CONFIRMADO,
        )

        self.assertIsNone(
            self.agendamento.cancelado_em,
        )
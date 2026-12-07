
from datetime import timedelta

from django.utils import timezone
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from ..models import Agendamento, Quadra


class AgendamentoAPITestCase(APITestCase):

    def setUp(self):
        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="85.00",
            ativa=True,
        )

        self.data_reserva = (
            timezone.localdate() + timedelta(days=2)
        )

        self.url = reverse("agendamento-list")

    def payload(self, horario="15:00:00",
                telefone="31999990000"):
        return {
            "quadra": self.quadra.id,
            "nome_cliente": "João Silva",
            "telefone_cliente": telefone,
            "data": self.data_reserva.isoformat(),
            "horario_inicio": horario,
        }

    def test_permitir_todos_os_horarios_oficiais(self):
        horarios = (
            "08:00:00",
            "09:30:00",
            "15:00:00",
            "17:00:00",
            "18:30:00",
        )

        for indice, horario in enumerate(horarios):
            with self.subTest(horario=horario):
                response = self.client.post(
                    self.url,
                    self.payload(
                        horario=horario,
                        telefone=f"3199999{indice:04d}",
                    ),
                    format="json",
                )

                self.assertEqual(
                    response.status_code,
                    status.HTTP_201_CREATED,
                    response.data,
                )

        self.assertEqual(
            Agendamento.objects.count(),
            5,
        )

    def test_rejeitar_horarios_fora_da_grade_oficial(self):
        horarios = (
            "00:00:00",
            "07:00:00",
            "08:30:00",
            "09:00:00",
            "10:00:00",
            "12:00:00",
            "14:00:00",
            "16:00:00",
            "18:00:00",
            "20:00:00",
            "23:59:00",
            "08:00:01",
        )

        for horario in horarios:
            with self.subTest(horario=horario):
                response = self.client.post(
                    self.url,
                    self.payload(horario=horario),
                    format="json",
                )

                self.assertEqual(
                    response.status_code,
                    status.HTTP_400_BAD_REQUEST,
                    response.data,
                )

                self.assertIn(
                    "horario_inicio",
                    response.data,
                )

        self.assertEqual(
            Agendamento.objects.count(),
            0,
        )

    def test_criar_agendamento_sem_autenticacao(self):
        response = self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_201_CREATED,
        )

    def test_confirmacao_automatica_do_agendamento(self):
        response = self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        self.assertEqual(
            response.data["status"],
            Agendamento.Status.CONFIRMADO,
        )

    def test_rejeitar_telefone_invalido(self):
        response = self.client.post(
            self.url,
            self.payload(telefone="123"),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_normalizar_telefone(self):
        response = self.client.post(
            self.url,
            self.payload(telefone="(31) 99999-0000"),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            response.data["telefone_cliente"],
            "31999990000",
        )

    def test_rejeitar_nome_incompleto(self):
        payload = self.payload()
        payload["nome_cliente"] = ""

        response = self.client.post(
            self.url,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_rejeitar_agendamento_em_data_passada(self):
        payload = self.payload()
        payload["data"] = (
            timezone.localdate() - timedelta(days=1)
        ).isoformat()

        response = self.client.post(
            self.url,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_rejeitar_agendamento_em_quadra_inativa(self):
        self.quadra.ativa = False
        self.quadra.save()

        response = self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_rejeitar_agendamento_em_quadra_inexistente(self):
        payload = self.payload()
        payload["quadra"] = 99999

        response = self.client.post(
            self.url,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_rejeitar_conflito_de_horario(self):
        self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        response = self.client.post(
            self.url,
            self.payload(telefone="31988887777"),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_permitir_reservas_em_horarios_distintos(self):
        primeira = self.client.post(
            self.url,
            self.payload("08:00:00"),
            format="json",
        )

        segunda = self.client.post(
            self.url,
            self.payload("09:30:00"),
            format="json",
        )

        self.assertEqual(
            primeira.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            segunda.status_code,
            status.HTTP_201_CREATED,
        )

    def test_permitir_mesmo_horario_em_quadras_diferentes(self):
        outra_quadra = Quadra.objects.create(
            nome="Quadra Secundaria",
            tipo_piso="Rapida",
            valor_hora="90.00",
            ativa=True,
        )

        primeira = self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        payload = self.payload()
        payload["quadra"] = outra_quadra.id
        payload["telefone_cliente"] = "31988887777"

        segunda = self.client.post(
            self.url,
            payload,
            format="json",
        )

        self.assertEqual(
            primeira.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            segunda.status_code,
            status.HTTP_201_CREATED,
        )

    def test_limite_de_dois_agendamentos_por_dia(self):
        primeira = self.client.post(
            self.url,
            self.payload("08:00:00"),
            format="json",
        )

        segunda = self.client.post(
            self.url,
            self.payload("09:30:00"),
            format="json",
        )

        terceira = self.client.post(
            self.url,
            self.payload("15:00:00"),
            format="json",
        )

        self.assertEqual(
            primeira.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            segunda.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            terceira.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_permitir_reservas_em_dias_diferentes(self):
        primeira = self.client.post(
            self.url,
            self.payload("08:00:00"),
            format="json",
        )

        payload = self.payload("09:30:00")
        payload["data"] = (
            self.data_reserva + timedelta(days=1)
        ).isoformat()

        segunda = self.client.post(
            self.url,
            payload,
            format="json",
        )

        self.assertEqual(
            primeira.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertEqual(
            segunda.status_code,
            status.HTTP_201_CREATED,
        )

    def test_consultar_horarios_ocupados(self):
        self.client.post(
            self.url,
            self.payload(),
            format="json",
        )

        url = reverse("agendamento-horarios-ocupados")

        response = self.client.get(
            url,
            {
                "quadra": self.quadra.id,
                "data": self.data_reserva.isoformat(),
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertIn(
            "15:00",
            response.data["horarios_ocupados"],
        )

    def test_consultar_horarios_sem_parametros(self):
        url = reverse("agendamento-horarios-ocupados")

        response = self.client.get(url)

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_consultar_horarios_com_data_invalida(self):
        url = reverse("agendamento-horarios-ocupados")

        response = self.client.get(
            url,
            {
                "quadra": self.quadra.id,
                "data": "data-invalida",
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

from datetime import timedelta

from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase
from unittest.mock import patch

from ..models import ConfiguracaoLocalizacao


class PrevisaoTempoAPITestCase(APITestCase):

    def setUp(self):
        self.url = reverse("previsao-tempo")

        self.data = (
            timezone.localdate() + timedelta(days=1)
        )

        self.horario = "10:00"

        ConfiguracaoLocalizacao.objects.create(
            latitude=-19.81,
            longitude=-43.17,
        )

    def previsao_mock(self):
        horario = f"{self.data}T10:00"

        return {
            "hourly": {
                "time": [horario],
                "temperature_2m": [25.0],
                "precipitation_probability": [10],
                "precipitation": [0.0],
                "weather_code": [1],
                "wind_speed_10m": [8.0],
            }
        }

    def test_consultar_previsao_com_dados_validos(self):
        with patch(
            "agendamentos.views.consultar_previsao",
            return_value=self.previsao_mock(),
        ):
            response = self.client.get(
                self.url,
                {
                    "data": self.data.isoformat(),
                    "horario": self.horario,
                },
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(response.data["temperatura"], 25.0)
        self.assertEqual(
            response.data["probabilidade_chuva"],
            10,
        )

    def test_consultar_sem_data(self):
        response = self.client.get(
            self.url,
            {"horario": self.horario},
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_consultar_sem_horario(self):
        response = self.client.get(
            self.url,
            {"data": self.data.isoformat()},
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_consultar_com_data_invalida(self):
        response = self.client.get(
            self.url,
            {
                "data": "data-invalida",
                "horario": self.horario,
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_consultar_com_horario_invalido(self):
        response = self.client.get(
            self.url,
            {
                "data": self.data.isoformat(),
                "horario": "25:90",
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_consultar_sem_localizacao_cadastrada(self):
        ConfiguracaoLocalizacao.objects.all().delete()

        response = self.client.get(
            self.url,
            {
                "data": self.data.isoformat(),
                "horario": self.horario,
            },
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_consultar_horario_sem_previsao_disponivel(self):
        with patch(
            "agendamentos.views.consultar_previsao",
            return_value={
                "hourly": {
                    "time": [],
                    "temperature_2m": [],
                    "precipitation_probability": [],
                    "precipitation": [],
                    "weather_code": [],
                    "wind_speed_10m": [],
                }
            },
        ):
            response = self.client.get(
                self.url,
                {
                    "data": self.data.isoformat(),
                    "horario": self.horario,
                },
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_api_meteorologica_indisponivel(self):
        import requests

        with patch(
            "agendamentos.views.consultar_previsao",
            side_effect=requests.RequestException,
        ):
            response = self.client.get(
                self.url,
                {
                    "data": self.data.isoformat(),
                    "horario": self.horario,
                },
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_502_BAD_GATEWAY,
        )

    def test_coordenadas_enviadas_para_api(self):
        with patch(
            "agendamentos.views.consultar_previsao",
            return_value=self.previsao_mock(),
        ) as mock_previsao:

            self.client.get(
                self.url,
                {
                    "data": self.data.isoformat(),
                    "horario": self.horario,
                },
            )

        mock_previsao.assert_called_once_with(
            -19.81,
            -43.17,
        )
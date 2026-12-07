
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase
from ..models import Quadra


User = get_user_model()


class QuadraAPITestCase(APITestCase):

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

        self.quadra_inativa = Quadra.objects.create(
            nome="Quadra Secundaria",
            tipo_piso="Rapida",
            valor_hora="90.00",
            ativa=False,
        )

        self.url_list = reverse("quadra-list")
        self.url_detail = reverse(
            "quadra-detail",
            args=[self.quadra.id],
        )

        self.client.force_authenticate(user=self.proprietario)

    def _payload(self):
        return {
            "nome": "Nova Quadra",
            "tipo_piso": "Saibro",
            "valor_hora": "100.00",
            "ativa": True,
        }

    def test_cadastrar_quadra_com_dados_validos(self):
        response = self.client.post(
            self.url_list,
            self._payload(),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_201_CREATED,
        )

        self.assertTrue(
            Quadra.objects.filter(nome="Nova Quadra").exists()
        )

    def test_cadastrar_quadra_com_campos_obrigatorios_vazios(self):
        response = self.client.post(
            self.url_list,
            {},
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_cadastrar_quadra_com_valor_negativo(self):
        payload = self._payload()
        payload["valor_hora"] = "-10.00"

        response = self.client.post(
            self.url_list,
            payload,
            format="json",
        )

        # este teste deve falhar enquanto não existir
        # validação de valores positivos no serializer
        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_cadastrar_quadra_com_valor_zero(self):
        payload = self._payload()
        payload["valor_hora"] = "0.00"

        response = self.client.post(
            self.url_list,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_editar_quadra_com_dados_validos(self):
        payload = self._payload()
        payload["nome"] = "Quadra Atualizada"

        response = self.client.put(
            self.url_detail,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.quadra.refresh_from_db()

        self.assertEqual(
            self.quadra.nome,
            "Quadra Atualizada",
        )

    def test_editar_quadra_com_valor_invalido(self):
        payload = self._payload()
        payload["valor_hora"] = "-50.00"

        response = self.client.put(
            self.url_detail,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_desativar_quadra(self):
        payload = self._payload()
        payload["ativa"] = False

        response = self.client.put(
            self.url_detail,
            payload,
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.quadra.refresh_from_db()
        self.assertFalse(self.quadra.ativa)

    def test_listagem_publica_exibe_apenas_quadras_ativas(self):
        self.client.force_authenticate(user=None)

        response = self.client.get(self.url_list)

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        ids = [item["id"] for item in response.data]

        self.assertIn(self.quadra.id, ids)
        self.assertNotIn(self.quadra_inativa.id, ids)

    def test_cliente_nao_consulta_quadra_inativa(self):
        self.client.force_authenticate(user=None)

        url = reverse(
            "quadra-detail",
            args=[self.quadra_inativa.id],
        )

        response = self.client.get(url)

        self.assertEqual(
            response.status_code,
            status.HTTP_404_NOT_FOUND,
        )

    def test_usuario_comum_nao_pode_editar_quadra(self):
        usuario = User.objects.create_user(
            username="cliente",
            password="Senha@123",
        )

        self.client.force_authenticate(user=usuario)

        response = self.client.put(
            self.url_detail,
            self._payload(),
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_403_FORBIDDEN,
        )
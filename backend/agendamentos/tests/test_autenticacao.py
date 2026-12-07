
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase


User = get_user_model()


class AutenticacaoAPITestCase(APITestCase):

    def setUp(self):
        self.usuario = User.objects.create_user(
            username="cliente",
            password="Senha@123",
        )

        self.proprietario = User.objects.create_user(
            username="proprietario",
            password="Senha@123",
            is_staff=True,
        )

        self.url_login = reverse("api-login")
        self.url_quadras = reverse("quadra-list")

    def test_login_com_credenciais_validas(self):
        response = self.client.post(
            self.url_login,
            {
                "username": "proprietario",
                "password": "Senha@123",
            },
            format="json",
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn("token", response.data)

    def test_logout_invalida_token(self):
        login = self.client.post(
            self.url_login,
            {
                "username": "proprietario",
                "password": "Senha@123",
            },
            format="json",
        )

        self.assertEqual(
            login.status_code,
            status.HTTP_200_OK,
        )

        token = login.data["token"]

        self.client.credentials(
            HTTP_AUTHORIZATION=f"Token {token}"
        )

        url_agendamentos = reverse("agendamento-list")

        antes_logout = self.client.get(url_agendamentos)

        self.assertEqual(
            antes_logout.status_code,
            status.HTTP_200_OK,
        )

        logout = self.client.post(reverse("api-logout"))

        self.assertEqual(
            logout.status_code,
            status.HTTP_200_OK,
        )

        depois_logout = self.client.get(url_agendamentos)

        self.assertEqual(
            depois_logout.status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

    def test_login_com_senha_incorreta(self):
        response = self.client.post(
            self.url_login,
            {
                "username": "cliente",
                "password": "SenhaErrada",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_login_com_usuario_inexistente(self):
        response = self.client.post(
            self.url_login,
            {
                "username": "inexistente",
                "password": "Senha@123",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_acesso_administrativo_sem_token(self):
        response = self.client.post(
            self.url_quadras,
            {
                "nome": "Quadra Teste",
                "tipo_piso": "Saibro",
                "valor_hora": "80.00",
                "ativa": True,
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

    def test_acesso_administrativo_com_usuario_comum(self):
        self.client.force_authenticate(user=self.usuario)

        response = self.client.post(
            self.url_quadras,
            {
                "nome": "Quadra Teste",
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

    def test_acesso_administrativo_com_proprietario(self):
        self.client.force_authenticate(user=self.proprietario)

        response = self.client.post(
            self.url_quadras,
            {
                "nome": "Quadra Teste",
                "tipo_piso": "Saibro",
                "valor_hora": "80.00",
                "ativa": True,
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_201_CREATED,
        )

    def test_acesso_administrativo_com_token_invalido(self):
        self.client.credentials(
            HTTP_AUTHORIZATION="Token token_invalido"
        )

        response = self.client.get(self.url_quadras)

        response = self.client.post(
            self.url_quadras,
            {
                "nome": "Quadra Teste",
                "tipo_piso": "Saibro",
                "valor_hora": "80.00",
                "ativa": True,
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

    def test_multiplas_tentativas_de_login(self):
        for _ in range(5):
            response = self.client.post(
                self.url_login,
                {
                    "username": "cliente",
                    "password": "SenhaErrada",
                },
                format="json",
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )
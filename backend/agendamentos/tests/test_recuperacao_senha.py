
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from rest_framework.authtoken.models import Token
from rest_framework.test import APITestCase


User = get_user_model()


class RecuperacaoSenhaAPITestCase(APITestCase):

    def setUp(self):
        self.usuario = User.objects.create_user(
            username="proprietario",
            email="dono@quadras.com",
            password="Senha@123",
            is_staff=True,
        )

        self.url = reverse("recuperar-senha")

        self.token = Token.objects.create(
            user=self.usuario
        )

    def test_recuperar_senha_com_email_cadastrado(self):
        response = self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

    def test_recuperar_senha_com_email_inexistente(self):
        response = self.client.post(
            self.url,
            {
                "email": "inexistente@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_recuperar_senha_com_senha_fraca(self):
        response = self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "abc",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

        self.assertIn(
            "nova_senha",
            response.data,
        )

    def test_recuperar_senha_sem_email(self):
        response = self.client.post(
            self.url,
            {
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_400_BAD_REQUEST,
        )

    def test_login_com_senha_antiga_apos_recuperacao(self):
        self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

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
            status.HTTP_400_BAD_REQUEST,
        )

    def test_login_com_nova_senha_apos_recuperacao(self):
        self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        response = self.client.post(
            reverse("api-login"),
            {
                "username": "proprietario",
                "password": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertIn("token", response.data)

    def test_recuperacao_invalida_tokens_anteriores(self):
        token_antigo = self.token.key

        response = self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_200_OK,
        )

        self.assertFalse(
            Token.objects.filter(key=token_antigo).exists()
        )

    def test_recuperacao_nao_deve_revelar_email_cadastrado(self):
        existente = self.client.post(
            self.url,
            {
                "email": "dono@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        inexistente = self.client.post(
            self.url,
            {
                "email": "outro@quadras.com",
                "nova_senha": "NovaSenha@2026",
            },
            format="json",
        )

        self.assertEqual(
            existente.status_code,
            status.HTTP_200_OK,
        )

        self.assertEqual(
            inexistente.status_code,
            status.HTTP_400_BAD_REQUEST,
        )
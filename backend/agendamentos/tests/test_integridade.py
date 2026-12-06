
from datetime import timedelta, time

from django.db import IntegrityError, transaction
from django.test import TestCase
from django.utils import timezone

from ..models import Agendamento, Quadra, ConfiguracaoLocalizacao


class IntegridadeBancoTestCase(TestCase):

    def setUp(self):
        self.quadra = Quadra.objects.create(
            nome="Quadra Central",
            tipo_piso="Saibro",
            valor_hora="80.00",
            ativa=True,
        )

        self.data = timezone.localdate() + timedelta(days=1)

    def criar_agendamento(
        self,
        telefone="31999990000",
        horario=time(8, 0),
        slot=1,
        status_agendamento=Agendamento.Status.CONFIRMADO,
    ):
        return Agendamento.objects.create(
            quadra=self.quadra,
            nome_cliente="Cliente Teste",
            telefone_cliente=telefone,
            data=self.data,
            horario_inicio=horario,
            status=status_agendamento,
            slot_diario=slot,
        )

    def test_impedir_duplicidade_de_slot_do_cliente(self):
        self.criar_agendamento()

        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                self.criar_agendamento(
                    horario=time(9, 0),
                )

    def test_impedir_duplicidade_de_horario_da_quadra(self):
        self.criar_agendamento()

        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                self.criar_agendamento(
                    telefone="31988887777",
                )

    def test_impedir_slot_diario_maior_que_dois(self):
        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                self.criar_agendamento(slot=3)

    def test_permitir_reutilizacao_de_slot_cancelado(self):
        primeiro = self.criar_agendamento()

        primeiro.status = Agendamento.Status.CANCELADO
        primeiro.save()

        segundo = self.criar_agendamento(
            horario=time(9, 0),
        )

        self.assertEqual(segundo.slot_diario, 1)

    def test_permitir_reutilizacao_de_horario_cancelado(self):
        primeiro = self.criar_agendamento()

        primeiro.status = Agendamento.Status.CANCELADO
        primeiro.save()

        segundo = self.criar_agendamento(
            telefone="31988887777",
        )

        self.assertEqual(
            segundo.horario_inicio,
            primeiro.horario_inicio,
        )

    def test_impedir_exclusao_de_quadra_com_historico(self):
        self.criar_agendamento()

        with self.assertRaises(IntegrityError):
            with transaction.atomic():
                self.quadra.delete()

    def test_preservar_historico_de_agendamento_cancelado(self):
        agendamento = self.criar_agendamento()

        agendamento.status = Agendamento.Status.CANCELADO
        agendamento.cancelado_em = timezone.now()
        agendamento.save()

        self.assertTrue(
            Agendamento.objects.filter(
                pk=agendamento.pk
            ).exists()
        )

    def test_configuracao_localizacao_mantem_registro_unico(self):
        ConfiguracaoLocalizacao.objects.create(
            latitude=-19.81,
            longitude=-43.18,
        )

        configuracao = ConfiguracaoLocalizacao.objects.get(pk=1)

        configuracao.latitude = -19.81
        configuracao.longitude = -43.18
        configuracao.save()

        self.assertEqual(
            ConfiguracaoLocalizacao.objects.count(),
            1,
        )

        configuracao_atual = ConfiguracaoLocalizacao.objects.get(pk=1)

        self.assertEqual(configuracao_atual.latitude, -19.81)
        self.assertEqual(configuracao_atual.longitude, -43.18)
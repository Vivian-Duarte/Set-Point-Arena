
import re
from datetime import time

from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from django.utils import timezone
from rest_framework import serializers

from .models import Agendamento, Quadra



class QuadraSerializer(serializers.ModelSerializer):
    class Meta:
        model = Quadra
        fields = ["id", "nome", "tipo_piso", "valor_hora", "ativa"]

    def validate_nome(self, value):
        if not value or not value.strip():
            raise serializers.ValidationError("O nome da quadra não pode estar em branco.")
        return value.strip()

    def validate_valor_hora(self, value):
        if value <= 0:
            raise serializers.ValidationError("O valor por hora deve ser maior que zero.")
        return value


class AgendamentoSerializer(serializers.ModelSerializer):
    quadra_nome = serializers.CharField(source="quadra.nome", read_only=True)

    HORARIOS_OFICIAIS = (
        time(8, 0),
        time(9, 30),
        time(15, 0),
        time(17, 0),
        time(18, 30),
    )

    class Meta:
        model = Agendamento
        fields = [
            "id",
            "quadra",
            "quadra_nome",
            "nome_cliente",
            "telefone_cliente",
            "data",
            "horario_inicio",
            "status",
            "criado_em",
            "cancelado_em",
        ]
        read_only_fields = ["status", "criado_em", "cancelado_em"]



    def create(self, validated_data):
        validated_data["status"] = Agendamento.Status.CONFIRMADO

        status_ativos = (
            Agendamento.Status.PENDENTE,
            Agendamento.Status.CONFIRMADO,
        )

        for slot in (1, 2):
            try:
                with transaction.atomic():
                    dados_agendamento = {
                        **validated_data,
                        "slot_diario": slot,
                    }

                    return Agendamento.objects.create(**dados_agendamento)

            except IntegrityError:
                conflito_horario = Agendamento.objects.filter(
                    quadra=validated_data["quadra"],
                    data=validated_data["data"],
                    horario_inicio=validated_data["horario_inicio"],
                    status__in=status_ativos,
                ).exists()

                if conflito_horario:
                    raise serializers.ValidationError(
                        "Este horário já está reservado para esta quadra."
                    )

                slot_ocupado = Agendamento.objects.filter(
                    telefone_cliente=validated_data["telefone_cliente"],
                    data=validated_data["data"],
                    slot_diario=slot,
                    status__in=status_ativos,
                ).exists()

                if slot_ocupado:
                    continue

                raise

        raise serializers.ValidationError(
            "Limite atingido: cada cliente pode agendar no máximo "
            "2 horários por dia."
        )



    def validate_horario_inicio(self, value):
        if value not in self.HORARIOS_OFICIAIS:
            raise serializers.ValidationError(
                "Horário inválido. Os horários disponíveis são: "
                "08:00, 09:30, 15:00, 17:00 e 18:30."
            )

        return value

    def validate_data(self, value):
        if value < timezone.localdate():
            raise serializers.ValidationError("Não é possível fazer um agendamento em uma data passada.")
        return value
    
    def validate(self, attrs):
        quadra = attrs["quadra"]
        data = attrs["data"]
        horario_inicio = attrs["horario_inicio"]

        agora = timezone.localtime()
        if data == agora.date() and horario_inicio <= agora.time():
            raise serializers.ValidationError({
                "horario_inicio": "Não é possível agendar um horário que já passou."
            })

        telefone = re.sub(r"\D", "", attrs["telefone_cliente"])

        if len(telefone) not in (10, 11):
            raise serializers.ValidationError({
                "telefone_cliente": "Informe um telefone válido com DDD."
            })

        attrs["telefone_cliente"] = telefone

        if not quadra.ativa:
            raise serializers.ValidationError("Esta quadra não está ativa para agendamentos.")

        status_ativos = [Agendamento.Status.PENDENTE, Agendamento.Status.CONFIRMADO]

        conflito = Agendamento.objects.filter(
            quadra=quadra,
            data=data,
            horario_inicio=horario_inicio,
            status__in=status_ativos,
        ).exists()
        if conflito:
            raise serializers.ValidationError("Este horário já está reservado para esta quadra.")

        total_dia_cliente = Agendamento.objects.filter(
            telefone_cliente=telefone,
            data=data,
            status__in=status_ativos,
        ).count()
        if total_dia_cliente >= 2:
            raise serializers.ValidationError(
                "Limite atingido: cada cliente pode agendar no máximo 2 horários por dia."
            )

        return attrs

class RecuperarSenhaSerializer(serializers.Serializer):
    email = serializers.EmailField()
    nova_senha = serializers.CharField(write_only=True)

    def validate_email(self, value):
        User = get_user_model()
        if not User.objects.filter(email__iexact=value).exists():
            raise serializers.ValidationError("Nenhum proprietário encontrado com este e-mail.")
        return value

    def validate_nova_senha(self, value):
        criterios_nao_cumpridos = []

        if len(value) < 8:
            criterios_nao_cumpridos.append("Mínimo de 8 caracteres")
        if not re.search(r"[A-Z]", value):
            criterios_nao_cumpridos.append("Pelo menos uma letra maiúscula")
        if not re.search(r"[a-z]", value):
            criterios_nao_cumpridos.append("Pelo menos uma letra minúscula")
        if not re.search(r"\d", value):
            criterios_nao_cumpridos.append("Pelo menos um número")
        if not re.search(r"[!@#$%^&*(),.?\":{}|<>_\-+=/\\[\]~`]", value):
            criterios_nao_cumpridos.append("Pelo menos um caractere especial")

        if criterios_nao_cumpridos:
            raise serializers.ValidationError(criterios_nao_cumpridos)

        return value
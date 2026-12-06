import re
import requests
from datetime import datetime
from rest_framework.generics import get_object_or_404
from rest_framework.authtoken.views import ObtainAuthToken
from django.utils import timezone
from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Agendamento, Quadra, ConfiguracaoLocalizacao
from .serializers import AgendamentoSerializer, QuadraSerializer
from django.contrib.auth import get_user_model
from rest_framework import status
from rest_framework.authtoken.models import Token
from rest_framework.permissions import AllowAny
from rest_framework.views import APIView
from .serializers import RecuperarSenhaSerializer
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status

from .services.weather_service import consultar_previsao


class QuadraViewSet(viewsets.ModelViewSet):
    serializer_class = QuadraSerializer
    http_method_names = ["get", "post", "put", "patch", "head", "options"]

    def get_permissions(self):
        if self.action in ["list", "retrieve"]:
            return [permissions.AllowAny()]
        return [permissions.IsAdminUser()]

    def get_queryset(self):
        if self.request.user.is_authenticated and self.request.user.is_staff:
            return Quadra.objects.all()
        return Quadra.objects.filter(ativa=True)


class AgendamentoViewSet(viewsets.ModelViewSet):
    serializer_class = AgendamentoSerializer
    queryset = Agendamento.objects.select_related("quadra").all()
    http_method_names = ["get", "post", "put", "patch", "head", "options"]

    def _verificar_data_passada(self, agendamento):
        agora = timezone.localtime()
        hoje = agora.date()
        if agendamento.data < hoje or (
            agendamento.data == hoje and agendamento.horario_inicio <= agora.time()
        ):
            return Response(
                {"detail": "Agendamentos de datas ou horários passados são apenas para leitura e não podem ser alterados."},
                status=status.HTTP_400_BAD_REQUEST,
            )
        return None
    
    def update(self, request, *args, **kwargs):
        agendamento = self.get_object()
        erro_data = self._verificar_data_passada(agendamento)
        if erro_data:
            return erro_data
        return super().update(request, *args, **kwargs)
    
    def get_permissions(self):
        if self.action in [
            "create",
            "horarios_ocupados",
            "pagar",
            "cancelar",
            "consultar_status",
        ]:
            return [permissions.AllowAny()]

        return [permissions.IsAdminUser()]

    def get_queryset(self):
        qs = super().get_queryset()

        data = self.request.query_params.get("data")
        data_inicio = self.request.query_params.get("data_inicio")
        data_fim = self.request.query_params.get("data_fim")

        if data:
            qs = qs.filter(data=data)

        if data_inicio:
            qs = qs.filter(data__gte=data_inicio)

        if data_fim:
            qs = qs.filter(data__lte=data_fim)

        return qs

    @action(detail=False, methods=["get"], url_path="horarios-ocupados")
    def horarios_ocupados(self, request):
        quadra_id = request.query_params.get("quadra")
        data = request.query_params.get("data")

        if not quadra_id or not data:
            return Response(
                {"detail": "Informe os parâmetros 'quadra' e 'data'."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            quadra_id = int(quadra_id)
        except (TypeError, ValueError):
            return Response(
                {"detail": "O identificador da quadra deve ser um número inteiro."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            data_consulta = datetime.strptime(data, "%Y-%m-%d").date()
        except ValueError:
            return Response(
                {"detail": "A data deve estar no formato AAAA-MM-DD."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            quadra = Quadra.objects.get(pk=quadra_id, ativa=True)
        except Quadra.DoesNotExist:
            return Response(
                {"detail": "Quadra não encontrada ou inativa."},
                status=status.HTTP_404_NOT_FOUND,
            )


        horarios_ocupados = (
            Agendamento.objects.filter(
                quadra=quadra,
                data=data_consulta,
                status__in=[
                    Agendamento.Status.PENDENTE,
                    Agendamento.Status.CONFIRMADO,
                ],
            )
            .order_by("horario_inicio")
            .values_list("horario_inicio", flat=True)
        )

        return Response(
            {
                "quadra": quadra.id,
                "data": data_consulta.isoformat(),
                "horarios_ocupados": [
                    horario.strftime("%H:%M")
                    for horario in horarios_ocupados
                ],
            }
        )

    @action(detail=True, methods=["post"], url_path="consultar-status")
    def consultar_status(self, request, pk=None):
        telefone = request.data.get("telefone_cliente", "")

        if not isinstance(telefone, str):
            telefone = ""

        telefone = re.sub(r"\D", "", telefone)

        if len(telefone) not in (10, 11):
            return Response(
                {"detail": "Informe um telefone válido com DDD."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        agendamento = get_object_or_404(
            Agendamento.objects.all(),
            pk=pk,
            telefone_cliente=telefone,
        )

        return Response(
            {
                "id": agendamento.id,
                "status": agendamento.status,
            },
            status=status.HTTP_200_OK,
        )

    @action(detail=True, methods=["post"], permission_classes=[AllowAny])
    def cancelar(self, request, pk=None):
        is_proprietario = (
            request.user.is_authenticated
            and request.user.is_staff
        )

        if is_proprietario:
            agendamento = self.get_object()
        else:
            telefone = request.data.get("telefone_cliente", "")

            if not isinstance(telefone, str):
                telefone = ""

            telefone = re.sub(r"\D", "", telefone)

            if len(telefone) not in (10, 11):
                return Response(
                    {"detail": "Informe um telefone válido com DDD."},
                    status=status.HTTP_400_BAD_REQUEST,
                )

            agendamento = get_object_or_404(
                self.get_queryset(),
                pk=pk,
                telefone_cliente=telefone,
            )

        erro_data = self._verificar_data_passada(agendamento)
        if erro_data:
            return erro_data
        
        if agendamento.status == Agendamento.Status.CANCELADO:
            return Response(
                {"detail": "Agendamento já está cancelado."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        registros_atualizados = Agendamento.objects.filter(
            pk=agendamento.pk,
            status__in=[
                Agendamento.Status.PENDENTE,
                Agendamento.Status.CONFIRMADO,
            ],
        ).update(
            status=Agendamento.Status.CANCELADO,
            cancelado_em=timezone.now(),
        )

        if registros_atualizados == 0:
            return Response(
                {"detail": "Agendamento não está mais ativo."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        agendamento.refresh_from_db()

        return Response(self.get_serializer(agendamento).data)
    
class RecuperarSenhaView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = RecuperarSenhaSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        User = get_user_model()
        user = User.objects.get(email__iexact=serializer.validated_data["email"])
        user.set_password(serializer.validated_data["nova_senha"])
        user.save()

        # Invalida tokens antigos para forçar novo login com a nova senha
        Token.objects.filter(user=user).delete()

        return Response(
            {"detail": "Senha alterada com sucesso."},
            status=status.HTTP_200_OK,
        )

class PrevisaoTempoView(APIView):

    def get(self, request):
        data = request.query_params.get("data")
        horario = request.query_params.get("horario")

        if not data or not horario:
            return Response(
                {"erro": "Informe a data e o horário do agendamento."},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            data_agendamento = datetime.strptime(
                data, "%Y-%m-%d"
            ).date()

            horario_agendamento = datetime.strptime(
                horario, "%H:%M"
            ).time()

        except ValueError:
            return Response(
                {"erro": "Data ou horário inválido."},
                status=status.HTTP_400_BAD_REQUEST
            )

        configuracao = ConfiguracaoLocalizacao.objects.first()

        if not configuracao:
            return Response(
                {"erro": "Localização do estabelecimento não cadastrada."},
                status=status.HTTP_404_NOT_FOUND
            )

        try:
            previsao = consultar_previsao(
                configuracao.latitude,
                configuracao.longitude
            )

            previsao_horaria = previsao.get("hourly", {})
            horarios = previsao_horaria.get("time", [])

            horario_consulta = (
                f"{data_agendamento}T{horario_agendamento.hour:02d}:00"
            )

            try:
                indice = horarios.index(horario_consulta)
            except ValueError:
                return Response(
                    {
                        "erro": (
                            "Não há previsão disponível para essa data "
                            "e horário."
                        )
                    },
                    status=status.HTTP_404_NOT_FOUND
                )

            return Response({
                "data": str(data_agendamento),
                "horario": str(horario_agendamento),
                "temperatura": previsao_horaria["temperature_2m"][indice],
                "probabilidade_chuva": previsao_horaria[
                    "precipitation_probability"
                ][indice],
                "precipitacao": previsao_horaria["precipitation"][indice],
                "codigo_tempo": previsao_horaria["weather_code"][indice],
                "velocidade_vento": previsao_horaria[
                    "wind_speed_10m"
                ][indice],
            })

        except requests.RequestException:
            return Response(
                {"erro": "Não foi possível consultar a previsão do tempo."},
                status=status.HTTP_502_BAD_GATEWAY
            )
class LoginProprietarioView(ObtainAuthToken):
    def post(self, request, *args, **kwargs):
        serializer = self.serializer_class(
            data=request.data, context={"request": request}
        )
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data["user"]

        if not user.is_staff:
            return Response(
                {"detail": "Acesso permitido apenas para proprietários."},
                status=status.HTTP_403_FORBIDDEN,
            )

        token, _ = Token.objects.get_or_create(user=user)
        return Response({"token": token.key})


class LogoutView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        if request.auth:
            request.auth.delete()
        return Response(
            {"detail": "Logout realizado com sucesso."},
            status=status.HTTP_200_OK,
        )
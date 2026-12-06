from django.urls import include, path
from rest_framework.routers import DefaultRouter
from .views import (
    AgendamentoViewSet,
    LoginProprietarioView,
    LogoutView,
    PrevisaoTempoView,
    QuadraViewSet,
    RecuperarSenhaView,
)

router = DefaultRouter()
router.register("quadras", QuadraViewSet, basename="quadra")
router.register("agendamentos", AgendamentoViewSet, basename="agendamento")

urlpatterns = [
    path("auth/login/", LoginProprietarioView.as_view(), name="api-login"),
    path("auth/logout/", LogoutView.as_view(), name="api-logout"),
    path("", include(router.urls)),
    path("auth/recuperar-senha/", RecuperarSenhaView.as_view(), name="recuperar-senha"),
    path("previsao/", PrevisaoTempoView.as_view(), name="previsao-tempo"),
]
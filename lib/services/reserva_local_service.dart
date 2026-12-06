import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/agendamento.dart';

class ReservaLocalService {
  String get _storageKey => 'set_point_arena.reservas.v1.${ApiConfig.baseUrl}';

  Future<void> _filaGravacao = Future<void>.value();

  Future<List<Agendamento>> carregarReservas() async {
    final preferences = SharedPreferencesAsync();

    final conteudo = await preferences.getString(_storageKey);

    if (conteudo == null || conteudo.isEmpty) {
      return [];
    }

    final dados = jsonDecode(conteudo);

    if (dados is! List) {
      throw const FormatException('Formato das reservas armazenadas inválido.');
    }

    final reservas = <int, Agendamento>{};
    final agora = DateTime.now();

    for (final item in dados) {
      try {
        if (item is! Map) continue;

        final reserva = Agendamento.fromJson(Map<String, dynamic>.from(item));

        if (reserva.status != 'CONFIRMADO' && reserva.status != 'PENDENTE') {
          continue;
        }

        final horario = reserva.horarioInicio.split(':');

        final inicio = DateTime(
          reserva.data.year,
          reserva.data.month,
          reserva.data.day,
          int.parse(horario[0]),
          int.parse(horario[1]),
        );

        if (!inicio.isAfter(agora)) {
          continue;
        }

        reservas[reserva.id] = reserva;
      } catch (_) {
        // Ignora registros locais inválidos.
        continue;
      }
    }

    return reservas.values.toList();
  }

  Future<void> salvarReservas(List<Agendamento> reservas) {
    final conteudo = jsonEncode(
      reservas.map((reserva) => reserva.toJson()).toList(),
    );

    final gravacao = _filaGravacao.then((_) async {
      final preferences = SharedPreferencesAsync();

      await preferences.setString(_storageKey, conteudo);
    });

    _filaGravacao = gravacao.catchError((Object error) {});

    return gravacao;
  }
}

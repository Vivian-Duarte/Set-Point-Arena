import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/agendamento.dart';
import 'api_exception.dart';
import 'auth_service.dart';

class AgendamentoService {
  AgendamentoService({http.Client? client}) : this._internal(client);

  AgendamentoService._internal(this._client);

  final http.Client? _client;

  Future<http.Response> _get(Uri uri, {String? token}) {
    final headers = token == null
        ? {'Accept': 'application/json'}
        : AuthService.authenticatedHeaders(token);

    final client = _client;

    if (client != null) {
      return client.get(uri, headers: headers);
    }

    return http.get(uri, headers: headers);
  }

  Future<http.Response> _post(
    Uri uri, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) ...AuthService.authenticatedHeaders(token),
    };

    final encodedBody = jsonEncode(body);
    final client = _client;

    if (client != null) {
      return client.post(uri, headers: headers, body: encodedBody);
    }

    return http.post(uri, headers: headers, body: encodedBody);
  }

  Future<List<Agendamento>> listarAgendamentosProprietario({
    required String token,
    DateTime? data,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) async {
    if (data != null && (dataInicio != null || dataFim != null)) {
      throw ArgumentError('Informe uma data específica ou um período.');
    }

    if (dataInicio != null &&
        dataFim != null &&
        _formatarData(dataInicio).compareTo(_formatarData(dataFim)) > 0) {
      throw ArgumentError(
        'A data inicial não pode ser posterior à data final.',
      );
    }

    final queryParameters = <String, String>{
      if (data != null) 'data': _formatarData(data),
      if (dataInicio != null) 'data_inicio': _formatarData(dataInicio),
      if (dataFim != null) 'data_fim': _formatarData(dataFim),
    };

    final uri = ApiConfig.endpoint(
      'agendamentos/',
      queryParameters: queryParameters,
    );

    final response = await _get(
      uri,
      token: token,
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! List) {
      throw const FormatException('Formato da lista de agendamentos inválido.');
    }

    return dados.map<Agendamento>((item) {
      if (item is! Map) {
        throw const FormatException('Agendamento inválido.');
      }

      return Agendamento.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<Agendamento> cancelarAgendamentoProprietario({
    required String token,
    required int id,
  }) async {
    final uri = ApiConfig.endpoint('agendamentos/$id/cancelar/');

    final response = await _post(
      uri,
      body: <String, dynamic>{},
      token: token,
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de cancelamento inválida.');
    }

    return Agendamento.fromJson(Map<String, dynamic>.from(dados));
  }

  String _formatarData(DateTime data) {
    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');

    return '$ano-$mes-$dia';
  }

  String _normalizarHorario(dynamic horario) {
    if (horario is! String) {
      throw const FormatException('Horário recebido possui formato inválido.');
    }

    final valor = horario.trim();

    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(?::[0-5]\d)?$');

    final match = regex.firstMatch(valor);

    if (match == null) {
      throw FormatException('Horário inválido: $valor');
    }

    return '${match.group(1)}:${match.group(2)}';
  }

  String _formatarHorarioParaEnvio(String horario) {
    final valor = horario.trim();

    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(?::[0-5]\d)?$');

    if (!regex.hasMatch(valor)) {
      throw FormatException('Horário inválido: $valor');
    }

    return valor.length == 5 ? '$valor:00' : valor;
  }

  Future<Set<String>> listarHorariosOcupados({
    required int quadraId,
    required DateTime data,
  }) async {
    final uri = ApiConfig.endpoint(
      'agendamentos/horarios-ocupados/',
      queryParameters: {
        'quadra': quadraId.toString(),
        'data': _formatarData(data),
      },
    );

    final response = await _get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Formato de resposta dos horários inválido.');
    }

    final horarios = dados['horarios_ocupados'];

    if (horarios is! List) {
      throw const FormatException('Lista de horários ocupados inválida.');
    }

    final horariosNormalizados = <String>{};

    for (final horario in horarios) {
      horariosNormalizados.add(_normalizarHorario(horario));
    }

    return horariosNormalizados;
  }

  Future<Agendamento> criarAgendamento({
    required int quadraId,
    required String nomeCliente,
    required String telefoneCliente,
    required DateTime data,
    required String horarioInicio,
  }) async {
    final uri = ApiConfig.endpoint('agendamentos/');

    final response = await _post(
      uri,
      body: {
        'quadra': quadraId,
        'nome_cliente': nomeCliente,
        'telefone_cliente': telefoneCliente,
        'data': _formatarData(data),
        'horario_inicio': _formatarHorarioParaEnvio(horarioInicio),
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de agendamento inválida.');
    }

    return Agendamento.fromJson(Map<String, dynamic>.from(dados));
  }

  Future<String> consultarStatusAgendamento({
    required int agendamentoId,
    required String telefoneCliente,
  }) async {
    final uri = ApiConfig.endpoint(
      'agendamentos/$agendamentoId/consultar-status/',
    );

    final response = await _post(
      uri,
      body: {'telefone_cliente': telefoneCliente},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map ||
        dados['id'] != agendamentoId ||
        dados['status'] is! String) {
      throw const FormatException('Resposta da consulta de reserva inválida.');
    }

    final status = dados['status'] as String;

    const statusValidos = {'PENDENTE', 'CONFIRMADO', 'CANCELADO', 'EXPIRADO'};

    if (!statusValidos.contains(status)) {
      throw const FormatException('Status de reserva desconhecido.');
    }

    return status;
  }

  Future<Agendamento> cancelarAgendamento({
    required int agendamentoId,
    required String telefoneCliente,
  }) async {
    final uri = ApiConfig.endpoint('agendamentos/$agendamentoId/cancelar/');

    final response = await _post(
      uri,
      body: {'telefone_cliente': telefoneCliente},
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de cancelamento inválida.');
    }

    return Agendamento.fromJson(Map<String, dynamic>.from(dados));
  }
}

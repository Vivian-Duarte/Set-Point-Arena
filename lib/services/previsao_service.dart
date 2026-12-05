import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/previsao_tempo.dart';
import 'api_exception.dart';

class PrevisaoService {
  PrevisaoService({http.Client? client}) : _client = client;

  final http.Client? _client;

  String _formatarData(DateTime data) {
    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');

    return '$ano-$mes-$dia';
  }

  /// [horario] no formato "HH:MM" (ex.: "17:00").
  Future<PrevisaoTempo> consultarPrevisao({
    required DateTime data,
    required String horario,
  }) async {
    final uri = ApiConfig.endpoint(
      'previsao/',
      queryParameters: {'data': _formatarData(data), 'horario': horario},
    );

    final headers = {'Accept': 'application/json'};
    final client = _client;

    final response = client != null
        ? await client.get(uri, headers: headers)
        : await http.get(uri, headers: headers);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de previsão do tempo inválida.');
    }

    return PrevisaoTempo.fromJson(Map<String, dynamic>.from(dados));
  }
}
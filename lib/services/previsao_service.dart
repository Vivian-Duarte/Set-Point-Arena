import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/previsao_tempo.dart';
import 'api_exception.dart';

class PrevisaoService {
  const PrevisaoService(this._client);

  final http.Client _client;

  Future<PrevisaoTempo> consultarPrevisao({
    required DateTime data,
    required String horario,
  }) async {
    final horarioNormalizado = horario.trim();

    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

    if (!regex.hasMatch(horarioNormalizado)) {
      throw const FormatException('Horário da previsão inválido.');
    }

    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');

    final uri = ApiConfig.endpoint(
      'previsao/',
      queryParameters: {
        'data': '$ano-$mes-$dia',
        'horario': horarioNormalizado,
      },
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta meteorológica inválida.');
    }

    return PrevisaoTempo.fromJson(Map<String, dynamic>.from(dados));
  }
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gps/services/api_exception.dart';
import 'package:gps/services/previsao_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _previsao() {
  return {
    'data': '2026-12-07',
    'horario': '15:00:00',
    'temperatura': 26.6,
    'probabilidade_chuva': 58,
    'precipitacao': 0.3,
    'codigo_tempo': 51,
    'velocidade_vento': 6,
  };
}

http.Response _response(Object body, int statusCode) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('Servico de previsao meteorologica', () {
    test('Consulta previsao com data e horario corretos', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');

        expect(request.url.path, '/api/previsao/');

        expect(request.url.queryParameters, {
          'data': '2026-12-07',
          'horario': '15:00',
        });

        expect(request.headers['authorization'], isNull);

        return _response(_previsao(), 200);
      });

      final service = PrevisaoService(client);

      final result = await service.consultarPrevisao(
        data: DateTime(2026, 12, 7),
        horario: '15:00',
      );

      expect(result.data, DateTime(2026, 12, 7));
      expect(result.horario, '15:00:00');
      expect(result.temperatura, 26.6);
      expect(result.probabilidadeChuva, 58);
      expect(result.precipitacao, 0.3);
      expect(result.codigoTempo, 51);
      expect(result.velocidadeVento, 6);
      expect(result.descricao, 'Garoa');
      expect(result.possuiPrevisaoDeChuva, isTrue);
    });

    test('Trata ausencia de previsao meteorologica', () async {
      final client = MockClient((request) async {
        return _response({'erro': 'Não há previsão disponível.'}, 404);
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '15:00',
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('Trata indisponibilidade do servico externo', () async {
      final client = MockClient((request) async {
        return _response({
          'erro': 'Não foi possível consultar a previsão.',
        }, 502);
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '15:00',
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            502,
          ),
        ),
      );
    });

    test('Rejeita resposta com formato invalido', () async {
      final client = MockClient((request) async {
        return _response([], 200);
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '15:00',
        ),
        throwsFormatException,
      );
    });

    test('Rejeita campos meteorologicos ausentes', () async {
      final client = MockClient((request) async {
        final dados = _previsao();

        dados.remove('temperatura');

        return _response(dados, 200);
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '15:00',
        ),
        throwsFormatException,
      );
    });

    test('Rejeita horario invalido antes da consulta', () async {
      final client = MockClient((request) async {
        fail('Uma requisicao nao deveria ser realizada.');
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '25:00',
        ),
        throwsFormatException,
      );
    });

    test('Trata falha de conexao com o backend', () async {
      final client = MockClient((request) async {
        throw http.ClientException('Servidor indisponivel');
      });

      final service = PrevisaoService(client);

      await expectLater(
        service.consultarPrevisao(
          data: DateTime(2026, 12, 7),
          horario: '15:00',
        ),
        throwsA(isA<http.ClientException>()),
      );
    });
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gps/services/agendamento_service.dart';
import 'package:gps/services/api_exception.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _booking({int id = 1, String status = 'CONFIRMADO'}) {
  return {
    'id': id,
    'quadra': 2,
    'quadra_nome': 'Quadra Central',
    'nome_cliente': 'Cliente Teste',
    'telefone_cliente': '31999990000',
    'data': '2026-12-06',
    'horario_inicio': '08:00:00',
    'status': status,
  };
}

http.Response _jsonResponse(Object body, int statusCode) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('Consulta administrativa de agendamentos', () {
    test('Lista agendamentos utilizando token de autenticacao', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');

        expect(request.url.path, '/api/agendamentos/');

        expect(request.headers['authorization'], 'Token token-teste');

        expect(request.url.queryParameters, isEmpty);

        return _jsonResponse([_booking(id: 1), _booking(id: 2)], 200);
      });

      final service = AgendamentoService(client: client);

      final result = await service.listarAgendamentosProprietario(
        token: 'token-teste',
      );

      expect(result.length, 2);
      expect(result.first.id, 1);
      expect(result.first.quadraNome, 'Quadra Central');
      expect(result.first.status, 'CONFIRMADO');
    });

    test('Consulta agendamentos por data especifica', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');

        expect(request.url.queryParameters, {'data': '2026-12-06'});

        expect(request.headers['authorization'], 'Token token-teste');

        return _jsonResponse([_booking()], 200);
      });

      final service = AgendamentoService(client: client);

      final result = await service.listarAgendamentosProprietario(
        token: 'token-teste',
        data: DateTime(2026, 12, 6),
      );

      expect(result.length, 1);
      expect(result.first.data, DateTime(2026, 12, 6));
    });

    test('Consulta agendamentos por periodo', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters, {
          'data_inicio': '2026-12-01',
          'data_fim': '2026-12-31',
        });

        return _jsonResponse([_booking()], 200);
      });

      final service = AgendamentoService(client: client);

      final result = await service.listarAgendamentosProprietario(
        token: 'token-teste',
        dataInicio: DateTime(2026, 12, 1),
        dataFim: DateTime(2026, 12, 31),
      );

      expect(result.length, 1);
    });

    test('Retorna lista vazia quando nao existem agendamentos', () async {
      final client = MockClient((request) async {
        return _jsonResponse([], 200);
      });

      final service = AgendamentoService(client: client);

      final result = await service.listarAgendamentosProprietario(
        token: 'token-teste',
      );

      expect(result, isEmpty);
    });

    test('Trata erro de autenticacao na consulta', () async {
      final client = MockClient((request) async {
        return _jsonResponse({'detail': 'Token inválido.'}, 401);
      });

      final service = AgendamentoService(client: client);

      await expectLater(
        service.listarAgendamentosProprietario(token: 'token-invalido'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });

    test('Rejeita periodo com data inicial posterior a final', () async {
      final client = MockClient((request) async {
        fail('Uma requisição não deveria ser realizada.');
      });

      final service = AgendamentoService(client: client);

      await expectLater(
        service.listarAgendamentosProprietario(
          token: 'token-teste',
          dataInicio: DateTime(2026, 12, 31),
          dataFim: DateTime(2026, 12, 1),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Cancelamento administrativo de agendamentos', () {
    test('Cancela agendamento utilizando token do proprietario', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');

        expect(request.url.path, '/api/agendamentos/1/cancelar/');

        expect(request.headers['authorization'], 'Token token-teste');

        expect(jsonDecode(request.body), isEmpty);

        return _jsonResponse(_booking(status: 'CANCELADO'), 200);
      });

      final service = AgendamentoService(client: client);

      final result = await service.cancelarAgendamentoProprietario(
        token: 'token-teste',
        id: 1,
      );

      expect(result.id, 1);
      expect(result.status, 'CANCELADO');
    });

    test('Trata rejeicao de cancelamento pelo backend', () async {
      final client = MockClient((request) async {
        return _jsonResponse({
          'detail':
              'Agendamentos de datas passadas '
              'não podem ser alterados.',
        }, 400);
      });

      final service = AgendamentoService(client: client);

      await expectLater(
        service.cancelarAgendamentoProprietario(token: 'token-teste', id: 1),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            400,
          ),
        ),
      );
    });
  });
}

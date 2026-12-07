import 'package:flutter_test/flutter_test.dart';
import 'package:gps/models/agendamento.dart';
import 'package:gps/models/relatorio_locacoes.dart';

Agendamento _agendamento({
  required int id,
  int quadra = 1,
  String quadraNome = 'Quadra Central',
  String nomeCliente = 'Cliente Teste',
  String telefoneCliente = '31999990000',
  String status = 'CONFIRMADO',
  DateTime? data,
  String horarioInicio = '08:00:00',
}) {
  return Agendamento(
    id: id,
    quadra: quadra,
    quadraNome: quadraNome,
    nomeCliente: nomeCliente,
    telefoneCliente: telefoneCliente,
    data: data ?? DateTime(2026, 12, 6),
    horarioInicio: horarioInicio,
    status: status,
  );
}

void main() {
  group('Relatorio de locacoes', () {
    test('Gera relatorio vazio sem agendamentos', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([]);

      expect(relatorio.totalAgendamentos, 0);
      expect(relatorio.confirmados, 0);
      expect(relatorio.cancelados, 0);
      expect(relatorio.pendentes, 0);
      expect(relatorio.horasReservadas, 0);
      expect(relatorio.clientesDistintos, 0);
      expect(relatorio.porQuadra, isEmpty);
      expect(relatorio.porCliente, isEmpty);
    });

    test('Contabiliza corretamente os status', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1),
        _agendamento(id: 2),
        _agendamento(id: 3, status: 'CANCELADO'),
        _agendamento(id: 4, status: 'PENDENTE'),
      ]);

      expect(relatorio.totalAgendamentos, 4);
      expect(relatorio.confirmados, 2);
      expect(relatorio.cancelados, 1);
      expect(relatorio.pendentes, 1);
    });

    test('Calcula uma hora por reserva confirmada', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1),
        _agendamento(id: 2),
        _agendamento(id: 3),
        _agendamento(id: 4, status: 'CANCELADO'),
        _agendamento(id: 5, status: 'PENDENTE'),
      ]);

      expect(relatorio.horasReservadas, 3);
    });

    test('Agrupa locacoes confirmadas por quadra', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1),
        _agendamento(id: 2),
        _agendamento(id: 3, quadra: 2, quadraNome: 'Quadra 02'),
        _agendamento(
          id: 4,
          quadra: 2,
          quadraNome: 'Quadra 02',
          status: 'CANCELADO',
        ),
      ]);

      expect(relatorio.porQuadra.length, 2);

      expect(relatorio.porQuadra.first.id, 1);
      expect(relatorio.porQuadra.first.quantidade, 2);
      expect(relatorio.porQuadra.first.horasReservadas, 2);

      expect(relatorio.porQuadra.last.id, 2);
      expect(relatorio.porQuadra.last.quantidade, 1);
    });

    test('Agrupa clientes pelo telefone normalizado', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(
          id: 1,
          nomeCliente: 'Joao Silva',
          telefoneCliente: '31999990000',
        ),
        _agendamento(
          id: 2,
          nomeCliente: 'Joao Silva',
          telefoneCliente: '(31) 99999-0000',
        ),
        _agendamento(
          id: 3,
          nomeCliente: 'Maria Souza',
          telefoneCliente: '31988880000',
        ),
      ]);

      expect(relatorio.clientesDistintos, 2);

      expect(relatorio.porCliente.first.nome, 'Joao Silva');
      expect(relatorio.porCliente.first.quantidade, 2);
      expect(relatorio.porCliente.first.horasReservadas, 2);

      expect(relatorio.porCliente.last.nome, 'Maria Souza');
      expect(relatorio.porCliente.last.quantidade, 1);
    });

    test('Exclui reservas nao confirmadas dos agrupamentos', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1, status: 'CANCELADO'),
        _agendamento(id: 2, status: 'PENDENTE'),
      ]);

      expect(relatorio.totalAgendamentos, 2);
      expect(relatorio.confirmados, 0);
      expect(relatorio.horasReservadas, 0);
      expect(relatorio.clientesDistintos, 0);
      expect(relatorio.porQuadra, isEmpty);
      expect(relatorio.porCliente, isEmpty);
    });

    test('Ordena reservas do cliente por data e horario', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(
          id: 3,
          data: DateTime(2026, 12, 7),
          horarioInicio: '15:00:00',
        ),
        _agendamento(
          id: 2,
          data: DateTime(2026, 12, 6),
          horarioInicio: '17:00:00',
        ),
        _agendamento(
          id: 1,
          data: DateTime(2026, 12, 6),
          horarioInicio: '08:00:00',
        ),
      ]);

      final reservas = relatorio.porCliente.first.agendamentos;

      expect(reservas.map((a) => a.id).toList(), [1, 2, 3]);
    });

    test('Identifica status desconhecidos sem contar locacoes', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1),
        _agendamento(id: 2, status: 'DESCONHECIDO'),
      ]);

      expect(relatorio.totalAgendamentos, 2);
      expect(relatorio.confirmados, 1);
      expect(relatorio.outrosStatus, 1);
      expect(relatorio.horasReservadas, 1);
    });

    test('Nao modifica a lista original de agendamentos', () {
      final agendamentos = [
        _agendamento(id: 3),
        _agendamento(id: 1),
        _agendamento(id: 2),
      ];

      RelatorioLocacoes.fromAgendamentos(agendamentos);

      expect(agendamentos.map((a) => a.id).toList(), [3, 1, 2]);
    });

    test('Nao agrupa clientes diferentes com telefone vazio', () {
      final relatorio = RelatorioLocacoes.fromAgendamentos([
        _agendamento(id: 1, nomeCliente: 'Cliente A', telefoneCliente: ''),
        _agendamento(id: 2, nomeCliente: 'Cliente B', telefoneCliente: ''),
      ]);

      expect(relatorio.clientesDistintos, 2);
      expect(relatorio.porCliente.length, 2);
    });
  });
}

import 'agendamento.dart';

class LocacoesPorQuadra {
  const LocacoesPorQuadra({
    required this.id,
    required this.nome,
    required this.quantidade,
  });

  final int id;
  final String nome;
  final int quantidade;

  int get horasReservadas => quantidade;
}

class LocacoesPorCliente {
  LocacoesPorCliente({
    required this.nome,
    required this.telefone,
    required List<Agendamento> agendamentos,
  }) : agendamentos = List.unmodifiable(agendamentos);

  final String nome;
  final String telefone;
  final List<Agendamento> agendamentos;

  int get quantidade => agendamentos.length;

  int get horasReservadas => quantidade;
}

class RelatorioLocacoes {
  RelatorioLocacoes._({
    required this.totalAgendamentos,
    required this.confirmados,
    required this.cancelados,
    required this.pendentes,
    required List<LocacoesPorQuadra> porQuadra,
    required List<LocacoesPorCliente> porCliente,
  }) : porQuadra = List.unmodifiable(porQuadra),
       porCliente = List.unmodifiable(porCliente);

  final int totalAgendamentos;
  final int confirmados;
  final int cancelados;
  final int pendentes;

  final List<LocacoesPorQuadra> porQuadra;
  final List<LocacoesPorCliente> porCliente;

  int get horasReservadas => confirmados;

  int get clientesDistintos => porCliente.length;

  int get outrosStatus =>
      totalAgendamentos - confirmados - cancelados - pendentes;

  factory RelatorioLocacoes.fromAgendamentos(List<Agendamento> agendamentos) {
    final confirmados = agendamentos
        .where((a) => a.status == 'CONFIRMADO')
        .toList();

    final cancelados = agendamentos
        .where((a) => a.status == 'CANCELADO')
        .length;

    final pendentes = agendamentos.where((a) => a.status == 'PENDENTE').length;

    final gruposQuadras = <int, List<Agendamento>>{};

    final gruposClientes = <String, List<Agendamento>>{};

    for (final agendamento in confirmados) {
      gruposQuadras.putIfAbsent(agendamento.quadra, () => []).add(agendamento);

      final telefoneNormalizado = agendamento.telefoneCliente.replaceAll(
        RegExp(r'\D'),
        '',
      );

      final chaveCliente = telefoneNormalizado.isEmpty
          ? 'agendamento-${agendamento.id}'
          : telefoneNormalizado;

      gruposClientes.putIfAbsent(chaveCliente, () => []).add(agendamento);
    }

    final porQuadra = gruposQuadras.entries.map((entry) {
      return LocacoesPorQuadra(
        id: entry.key,
        nome: entry.value.first.quadraNome,
        quantidade: entry.value.length,
      );
    }).toList();

    porQuadra.sort((a, b) {
      final quantidade = b.quantidade.compareTo(a.quantidade);

      if (quantidade != 0) return quantidade;

      return a.nome.compareTo(b.nome);
    });

    final porCliente = gruposClientes.values.map((reservas) {
      reservas.sort((a, b) {
        final data = a.data.compareTo(b.data);

        if (data != 0) return data;

        final horario = a.horarioInicio.compareTo(b.horarioInicio);

        if (horario != 0) return horario;

        return a.id.compareTo(b.id);
      });

      final cliente = reservas.last;

      return LocacoesPorCliente(
        nome: cliente.nomeCliente,
        telefone: cliente.telefoneCliente,
        agendamentos: reservas,
      );
    }).toList();

    porCliente.sort((a, b) {
      final quantidade = b.quantidade.compareTo(a.quantidade);

      if (quantidade != 0) return quantidade;

      return a.nome.compareTo(b.nome);
    });

    return RelatorioLocacoes._(
      totalAgendamentos: agendamentos.length,
      confirmados: confirmados.length,
      cancelados: cancelados,
      pendentes: pendentes,
      porQuadra: porQuadra,
      porCliente: porCliente,
    );
  }
}

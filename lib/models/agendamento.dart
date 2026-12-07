class Agendamento {
  const Agendamento({
    required this.id,
    required this.quadra,
    required this.quadraNome,
    required this.nomeCliente,
    required this.telefoneCliente,
    required this.data,
    required this.horarioInicio,
    required this.status,
  });

  final int id;
  final int quadra;
  final String quadraNome;
  final String nomeCliente;
  final String telefoneCliente;
  final DateTime data;
  final String horarioInicio;
  final String status;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quadra': quadra,
      'quadra_nome': quadraNome,
      'nome_cliente': nomeCliente,
      'telefone_cliente': telefoneCliente,
      'data': data.toIso8601String().split('T').first,
      'horario_inicio': horarioInicio,
      'status': status,
    };
  }

  factory Agendamento.fromJson(Map<String, dynamic> json) {
    return Agendamento(
      id: json['id'] as int,
      quadra: json['quadra'] as int,
      quadraNome: json['quadra_nome'] as String,
      nomeCliente: json['nome_cliente'] as String,
      telefoneCliente: json['telefone_cliente'] as String,
      data: DateTime.parse(json['data'] as String),
      horarioInicio: json['horario_inicio'] as String,
      status: json['status'] as String,
    );
  }
}

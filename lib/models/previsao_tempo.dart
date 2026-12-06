class PrevisaoTempo {
  const PrevisaoTempo({
    required this.data,
    required this.horario,
    required this.temperatura,
    required this.probabilidadeChuva,
    required this.precipitacao,
    required this.codigoTempo,
    required this.velocidadeVento,
  });

  final DateTime data;
  final String horario;
  final double temperatura;
  final double probabilidadeChuva;
  final double precipitacao;
  final int codigoTempo;
  final double velocidadeVento;

  factory PrevisaoTempo.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final horario = json['horario'];

    if (data is! String || horario is! String) {
      throw const FormatException('Data ou horário da previsão inválido.');
    }

    return PrevisaoTempo(
      data: DateTime.parse(data),
      horario: horario,
      temperatura: _numero(json, 'temperatura'),
      probabilidadeChuva: _numero(json, 'probabilidade_chuva'),
      precipitacao: _numero(json, 'precipitacao'),
      codigoTempo: _codigo(json),
      velocidadeVento: _numero(json, 'velocidade_vento'),
    );
  }

  static double _numero(Map<String, dynamic> json, String campo) {
    final valor = json[campo];

    if (valor is! num || !valor.isFinite) {
      throw FormatException('Campo meteorológico inválido: $campo.');
    }

    return valor.toDouble();
  }

  static int _codigo(Map<String, dynamic> json) {
    final valor = _numero(json, 'codigo_tempo');

    if (valor != valor.truncateToDouble()) {
      throw const FormatException('Código meteorológico inválido.');
    }

    return valor.toInt();
  }

  String get descricao {
    switch (codigoTempo) {
      case 0:
        return 'Céu limpo';

      case 1:
        return 'Predominantemente ensolarado';

      case 2:
        return 'Parcialmente nublado';

      case 3:
        return 'Nublado';

      case 45:
      case 48:
        return 'Neblina';

      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return 'Garoa';

      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return 'Chuva';

      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return 'Neve';

      case 95:
      case 96:
      case 99:
        return 'Tempestade';

      default:
        return 'Condição meteorológica não identificada';
    }
  }

  bool get possuiPrevisaoDeChuva {
    return probabilidadeChuva >= 50;
  }
}

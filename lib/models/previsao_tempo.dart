class PrevisaoTempo {
  const PrevisaoTempo({
    required this.temperatura,
    required this.probabilidadeChuva,
    required this.precipitacao,
    required this.codigoTempo,
    required this.velocidadeVento,
  });

  final double temperatura;
  final int probabilidadeChuva;
  final double precipitacao;
  final int codigoTempo;
  final double velocidadeVento;

  factory PrevisaoTempo.fromJson(Map<String, dynamic> json) {
    final temperatura = json['temperatura'];
    final codigo = json['codigo_tempo'];

    if (temperatura is! num || codigo is! num) {
      throw const FormatException('Resposta de previsão do tempo inválida.');
    }

    return PrevisaoTempo(
      temperatura: temperatura.toDouble(),
      probabilidadeChuva: (json['probabilidade_chuva'] as num?)?.round() ?? 0,
      precipitacao: (json['precipitacao'] as num?)?.toDouble() ?? 0,
      codigoTempo: codigo.toInt(),
      velocidadeVento: (json['velocidade_vento'] as num?)?.toDouble() ?? 0,
    );
  }
}
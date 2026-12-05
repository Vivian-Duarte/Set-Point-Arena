import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/previsao_tempo.dart';
import '../services/api_exception.dart';
import '../services/previsao_service.dart';

class WeatherForecast extends StatefulWidget {
  const WeatherForecast({
    super.key,
    required this.date,
    required this.time,
    this.service,
  });

  final DateTime date;

  /// Horário no formato "HH:MM". Se vazio, o widget não aparece.
  final String time;
  final PrevisaoService? service;

  @override
  State<WeatherForecast> createState() => _WeatherForecastState();
}

class _WeatherForecastState extends State<WeatherForecast> {
  late final PrevisaoService _service;

  PrevisaoTempo? _previsao;
  String? _mensagem;
  bool _carregando = false;
  int _requisicao = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? PrevisaoService();
    _carregar();
  }

  @override
  void didUpdateWidget(covariant WeatherForecast oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.date != widget.date || oldWidget.time != widget.time) {
      _carregar();
    }
  }

  Future<void> _carregar() async {
    final requisicao = ++_requisicao;

    if (widget.time.isEmpty) {
      setState(() {
        _previsao = null;
        _mensagem = null;
        _carregando = false;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagem = null;
    });

    try {
      final previsao = await _service.consultarPrevisao(
        data: widget.date,
        horario: widget.time,
      );

      // Ignora respostas antigas se data/horário mudaram nesse meio-tempo
      if (!mounted || requisicao != _requisicao) return;

      setState(() {
        _previsao = previsao;
        _carregando = false;
      });
    } catch (error) {
      if (!mounted || requisicao != _requisicao) return;

      setState(() {
        _previsao = null;
        _carregando = false;
        _mensagem = error is ApiException
            ? error.message
            : 'Não foi possível carregar a previsão do tempo.';
      });
    }
  }

  ({String texto, IconData icone}) _descrever(int codigo) {
    if (codigo == 0) {
      return (texto: 'Céu limpo', icone: Icons.wb_sunny_outlined);
    }
    if (codigo == 1 || codigo == 2) {
      return (texto: 'Parcialmente nublado', icone: Icons.wb_cloudy_outlined);
    }
    if (codigo == 3) {
      return (texto: 'Nublado', icone: Icons.cloud_outlined);
    }
    if (codigo == 45 || codigo == 48) {
      return (texto: 'Neblina', icone: Icons.blur_on);
    }
    if (codigo >= 51 && codigo <= 57) {
      return (texto: 'Garoa', icone: Icons.grain);
    }
    if ((codigo >= 61 && codigo <= 67) || (codigo >= 80 && codigo <= 82)) {
      return (texto: 'Chuva', icone: Icons.umbrella_outlined);
    }
    if ((codigo >= 71 && codigo <= 77) || codigo == 85 || codigo == 86) {
      return (texto: 'Neve', icone: Icons.ac_unit);
    }
    if (codigo >= 95) {
      return (texto: 'Tempestade', icone: Icons.thunderstorm_outlined);
    }

    return (texto: 'Tempo indefinido', icone: Icons.help_outline);
  }

  TextStyle _estilo({double size = 12, FontWeight? weight, double alpha = 0.7}) {
    return GoogleFonts.dmSans(
      color: Colors.white.withValues(alpha: alpha),
      fontSize: size,
      fontWeight: weight,
    );
  }

  Widget _conteudo() {
    if (_carregando) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
          ),
          const SizedBox(width: 10),
          Text('Consultando previsão...', style: _estilo()),
        ],
      );
    }

    final mensagem = _mensagem;
    if (mensagem != null) {
      return Text(mensagem, style: _estilo(size: 11));
    }

    final previsao = _previsao;
    if (previsao == null) return const SizedBox.shrink();

    final clima = _descrever(previsao.codigoTempo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(clima.icone, size: 26, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              '${previsao.temperatura.round()}°C',
              style: _estilo(size: 22, weight: FontWeight.w600, alpha: 1),
            ),
            const SizedBox(width: 10),
            Flexible(child: Text(clima.texto, style: _estilo())),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            Text('Chuva: ${previsao.probabilidadeChuva}%', style: _estilo(size: 11)),
            Text(
              'Vento: ${previsao.velocidadeVento.round()} km/h',
              style: _estilo(size: 11),
            ),
          ],
        ),
        if (previsao.probabilidadeChuva >= 60) ...[
          const SizedBox(height: 6),
          Text(
            'Alta chance de chuva neste horário.',
            style: _estilo(size: 11, weight: FontWeight.w600, alpha: 0.9),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.time.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Previsão do tempo · ${widget.time}',
            style: _estilo(size: 10, alpha: 0.6),
          ),
          const SizedBox(height: 8),
          _conteudo(),
        ],
      ),
    );
  }
}
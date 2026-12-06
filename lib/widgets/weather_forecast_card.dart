import 'package:material_ui/material_ui.dart';

import '../models/previsao_tempo.dart';
import '../services/api_exception.dart';
import '../services/previsao_service.dart';

const _green = Color(0xFF153F35);
const _blue = Color(0xFF39799B);
const _yellow = Color(0xFF8A6100);

class WeatherForecastCard extends StatefulWidget {
  const WeatherForecastCard({
    required this.service,
    required this.data,
    required this.horario,
    super.key,
  });

  final PrevisaoService service;
  final DateTime data;
  final String horario;

  @override
  State<WeatherForecastCard> createState() => _WeatherForecastCardState();
}

class _WeatherForecastCardState extends State<WeatherForecastCard> {
  late Future<PrevisaoTempo> _future;

  @override
  void initState() {
    super.initState();
    _future = _consultar();
  }

  @override
  void didUpdateWidget(covariant WeatherForecastCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.data != widget.data ||
        oldWidget.horario != widget.horario ||
        oldWidget.service != widget.service) {
      _future = _consultar();
    }
  }

  Future<PrevisaoTempo> _consultar() {
    return widget.service.consultarPrevisao(
      data: widget.data,
      horario: widget.horario,
    );
  }

  void _retry() {
    setState(() {
      _future = _consultar();
    });
  }

  String _formatarNumero(double valor, {int casas = 1}) {
    return valor.toStringAsFixed(casas).replaceAll('.', ',');
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

  IconData _iconeTempo(int codigo) {
    switch (codigo) {
      case 0:
      case 1:
        return Icons.wb_sunny;

      case 2:
      case 3:
      case 45:
      case 48:
        return Icons.cloud;

      case 95:
      case 96:
      case 99:
        return Icons.flash_on;

      default:
        return Icons.cloud_outlined;
    }
  }

  String _mensagemErro(Object? error) {
    if (error is ApiException) {
      if (error.statusCode == 404) {
        return 'Não há previsão disponível para '
            'a data e o horário selecionados.';
      }

      if (error.statusCode == 401 || error.statusCode == 403) {
        return 'A consulta meteorológica está '
            'temporariamente indisponível.';
      }
    }

    return 'Não foi possível consultar a previsão '
        'meteorológica neste momento.';
  }

  Widget _indicador({
    required IconData icon,
    required String titulo,
    required String valor,
  }) {
    return SizedBox(
      width: 115,
      child: Column(
        children: [
          Icon(icon, color: _blue, size: 25),
          const SizedBox(height: 8),
          Text(
            valor,
            style: const TextStyle(
              color: _green,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: _green),
          ),
          SizedBox(width: 12),
          Expanded(child: Text('Consultando previsão meteorológica...')),
        ],
      ),
    );
  }

  Widget _buildError(Object? error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: _yellow),
            const SizedBox(width: 10),
            Expanded(child: Text(_mensagemErro(error))),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Você pode continuar realizando seu '
          'agendamento normalmente.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _retry,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar novamente'),
        ),
      ],
    );
  }

  Widget _buildForecast(PrevisaoTempo previsao) {
    final hora = widget.horario.split(':').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '${_formatarData(widget.data)} • '
          'Previsão das $hora:00',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _iconeTempo(previsao.codigoTempo),
              color: previsao.codigoTempo <= 1
                  ? const Color(0xFFE8AC32)
                  : _blue,
              size: 56,
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_formatarNumero(previsao.temperatura)} °C',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _green,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    previsao.descricao,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 12,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _indicador(
                icon: Icons.umbrella,
                titulo: 'Chance de chuva',
                valor:
                    '${_formatarNumero(previsao.probabilidadeChuva, casas: 0)}%',
              ),
              _indicador(
                icon: Icons.water_drop,
                titulo: 'Precipitação',
                valor: '${_formatarNumero(previsao.precipitacao)} mm',
              ),
              _indicador(
                icon: Icons.air,
                titulo: 'Vento',
                valor: '${_formatarNumero(previsao.velocidadeVento)} km/h',
              ),
            ],
          ),
        ),
        if (previsao.possuiPrevisaoDeChuva) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4D6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: _yellow),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Existe possibilidade de chuva '
                    'no horário selecionado. '
                    'Você pode realizar sua reserva '
                    'normalmente.',
                    style: TextStyle(color: _yellow, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        const Divider(),
        const Text(
          'A previsão meteorológica é informativa '
          'e pode sofrer alterações.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_outlined, color: _green),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Previsão para seu agendamento',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _green,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            FutureBuilder<PrevisaoTempo>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return _buildLoading();
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return _buildError(snapshot.error);
                }

                return _buildForecast(snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }
}

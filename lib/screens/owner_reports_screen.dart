import 'package:material_ui/material_ui.dart';

import '../models/relatorio_locacoes.dart';
import '../services/agendamento_service.dart';
import '../services/api_exception.dart';

const _green = Color(0xFF153F35);
const _red = Color(0xFFB3261E);
const _yellow = Color(0xFF8A6100);

class OwnerReportsScreen extends StatefulWidget {
  const OwnerReportsScreen({
    required this.token,
    required this.service,
    super.key,
  });

  final String token;
  final AgendamentoService service;

  @override
  State<OwnerReportsScreen> createState() => _OwnerReportsScreenState();
}

class _OwnerReportsScreenState extends State<OwnerReportsScreen> {
  late DateTimeRange _periodo;

  RelatorioLocacoes? _relatorio;

  bool _loading = true;

  String? _error;

  @override
  void initState() {
    super.initState();

    _periodo = _mesAtual();

    _loadReport();
  }

  DateTimeRange _mesAtual() {
    final hoje = DateTime.now();

    return DateTimeRange(
      start: DateTime(hoje.year, hoje.month, 1),
      end: DateTime(hoje.year, hoje.month + 1, 0),
    );
  }

  String _formatDate(DateTime date) {
    final dia = date.day.toString().padLeft(2, '0');
    final mes = date.month.toString().padLeft(2, '0');

    return '$dia/$mes/${date.year}';
  }

  String _formatInterval(String horario) {
    final partes = horario.split(':');

    if (partes.length < 2) return horario;

    final hora = int.tryParse(partes[0]);
    final minuto = int.tryParse(partes[1]);

    if (hora == null ||
        minuto == null ||
        hora < 0 ||
        hora > 23 ||
        minuto < 0 ||
        minuto > 59) {
      return horario;
    }

    final inicio = hora.toString().padLeft(2, '0');

    final fim = ((hora + 1) % 24).toString().padLeft(2, '0');

    final minutos = minuto.toString().padLeft(2, '0');

    return '$inicio:$minutos – $fim:$minutos';
  }

  String _errorMessage(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 401) {
        return 'Sessão inválida. Saia e entre novamente.';
      }

      if (error.statusCode == 403) {
        return 'Você não possui permissão para consultar '
            'os relatórios.';
      }

      return error.message;
    }

    if (error is FormatException) {
      return 'O servidor retornou dados em formato inválido.';
    }

    return 'Não foi possível gerar o relatório. '
        'Verifique a conexão e tente novamente.';
  }

  Future<void> _loadReport() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
      _relatorio = null;
    });

    try {
      final agendamentos = await widget.service.listarAgendamentosProprietario(
        token: widget.token,
        dataInicio: _periodo.start,
        dataFim: _periodo.end,
      );

      final relatorio = RelatorioLocacoes.fromAgendamentos(agendamentos);

      if (!mounted) return;

      setState(() {
        _relatorio = relatorio;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = _errorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _selectPeriod() async {
    if (_loading) return;

    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      initialDateRange: _periodo,
      helpText: 'Selecionar período do relatório',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _periodo = selected;
    });

    await _loadReport();
  }

  Future<void> _selectCurrentMonth() async {
    if (_loading) return;

    setState(() {
      _periodo = _mesAtual();
    });

    await _loadReport();
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required IconData icon,
    Color color = _green,
  }) {
    return Card(
      color: Colors.white,
      child: SizedBox(
        width: 155,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(label),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Período do relatório',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${_formatDate(_periodo.start)} até '
              '${_formatDate(_periodo.end)}',
              style: const TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : _selectPeriod,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.date_range),
                  label: const Text('Selecionar período'),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _selectCurrentMonth,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Mês atual'),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _loadReport,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicators(RelatorioLocacoes relatorio) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _summaryCard(
          label: 'Agendamentos',
          value: '${relatorio.totalAgendamentos}',
          icon: Icons.calendar_month,
        ),
        _summaryCard(
          label: 'Confirmados',
          value: '${relatorio.confirmados}',
          icon: Icons.check_circle_outline,
        ),
        _summaryCard(
          label: 'Cancelados',
          value: '${relatorio.cancelados}',
          icon: Icons.cancel_outlined,
          color: _red,
        ),
        _summaryCard(
          label: 'Pendentes',
          value: '${relatorio.pendentes}',
          icon: Icons.schedule,
          color: _yellow,
        ),
        _summaryCard(
          label: 'Horas reservadas',
          value: '${relatorio.horasReservadas}h',
          icon: Icons.access_time,
        ),
        _summaryCard(
          label: 'Clientes distintos',
          value: '${relatorio.clientesDistintos}',
          icon: Icons.people_outline,
        ),
        if (relatorio.outrosStatus > 0)
          _summaryCard(
            label: 'Outros status',
            value: '${relatorio.outrosStatus}',
            icon: Icons.info_outline,
            color: Colors.grey,
          ),
      ],
    );
  }

  Widget _buildCourtReport(RelatorioLocacoes relatorio) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Locações confirmadas por quadra',
              style: TextStyle(
                color: _green,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Distribuição das reservas confirmadas '
              'no período selecionado.',
            ),
            const SizedBox(height: 20),
            if (relatorio.porQuadra.isEmpty)
              const Text('Não há locações confirmadas neste período.')
            else
              ...relatorio.porQuadra.map((quadra) {
                final proporcao = quadra.quantidade / relatorio.confirmados;

                final percentual = (proporcao * 100)
                    .toStringAsFixed(1)
                    .replaceAll('.', ',');

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              quadra.nome,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${quadra.quantidade} reserva(s)'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: proporcao,
                        minHeight: 10,
                        color: _green,
                        backgroundColor: const Color(0xFFE0EDDF),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${quadra.horasReservadas}h reservada(s)'
                        ' • $percentual% das confirmações',
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildClientReport(RelatorioLocacoes relatorio) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Clientes e reservas confirmadas',
              style: TextStyle(
                color: _green,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Selecione um cliente para consultar '
              'os detalhes de suas reservas.',
            ),
            const SizedBox(height: 16),
            if (relatorio.porCliente.isEmpty)
              const Text(
                'Não há clientes com reservas confirmadas '
                'neste período.',
              )
            else
              ...relatorio.porCliente.map((cliente) {
                return ExpansionTile(
                  leading: const Icon(Icons.person_outline, color: _green),
                  title: Text(
                    cliente.nome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${cliente.telefone}\n'
                    '${cliente.quantidade} reserva(s) • '
                    '${cliente.horasReservadas}h',
                  ),
                  children: [
                    ...cliente.agendamentos.map((a) {
                      return ListTile(
                        leading: const Icon(Icons.sports_tennis, color: _green),
                        title: Text(a.quadraNome),
                        subtitle: Text(
                          '${_formatDate(a.data)}\n'
                          '${_formatInterval(a.horarioInicio)}',
                        ),
                        trailing: Text('#${a.id}'),
                      );
                    }),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 40, color: _red),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadReport,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final relatorio = _relatorio;

    if (relatorio == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildIndicators(relatorio),
        const SizedBox(height: 24),
        if (relatorio.totalAgendamentos == 0) ...[
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'Não há agendamentos para o período '
                  'selecionado.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        _buildCourtReport(relatorio),
        const SizedBox(height: 16),
        _buildClientReport(relatorio),
        const SizedBox(height: 16),
        const Text(
          'Os indicadores de horas e clientes consideram '
          'somente reservas confirmadas. '
          'Cada reserva corresponde a uma hora.',
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Relatórios de locações',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Acompanhe os resultados das reservas '
              'por período.',
            ),
            const SizedBox(height: 24),
            _buildPeriodFilter(),
            const SizedBox(height: 24),
            _buildResults(),
          ],
        ),
      ),
    );
  }
}

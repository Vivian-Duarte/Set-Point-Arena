import 'package:material_ui/material_ui.dart';

import '../models/agendamento.dart';
import '../services/agendamento_service.dart';
import '../services/api_exception.dart';

const _green = Color(0xFF153F35);
const _red = Color(0xFFB3261E);

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({
    required this.token,
    required this.service,
    super.key,
  });

  final String token;
  final AgendamentoService service;

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  List<Agendamento> _agendamentos = [];

  DateTime? _dataInicio;
  DateTime? _dataFim;

  int _quadraId = 0;
  String _status = '';

  bool _loading = true;
  bool _cancelling = false;

  String? _error;

  bool get _busy => _loading || _cancelling;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDate(DateTime date) {
    final dia = date.day.toString().padLeft(2, '0');
    final mes = date.month.toString().padLeft(2, '0');

    return '$dia/$mes/${date.year}';
  }

  String _formatInterval(String time) {
    final parts = time.split(':');

    if (parts.length < 2) return time;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return time;
    }

    final start = hour.toString().padLeft(2, '0');
    final end = ((hour + 1) % 24).toString().padLeft(2, '0');

    final minutes = minute.toString().padLeft(2, '0');

    return '$start:$minutes – $end:$minutes';
  }

  String _errorMessage(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 401) {
        return 'Sessão inválida. Saia e entre novamente.';
      }

      if (error.statusCode == 403) {
        return 'Você não possui permissão para esta operação.';
      }

      return error.message;
    }

    if (error is FormatException) {
      return 'O servidor retornou dados em formato inválido.';
    }

    return 'Não foi possível conectar ao servidor. '
        'Tente novamente.';
  }

  Future<void> _loadBookings() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final inicio = _dataInicio;
      final fim = _dataFim;

      final dataEspecifica = inicio != null && fim != null && inicio == fim;

      final dados = await widget.service.listarAgendamentosProprietario(
        token: widget.token,
        data: dataEspecifica ? inicio : null,
        dataInicio: dataEspecifica ? null : inicio,
        dataFim: dataEspecifica ? null : fim,
      );

      dados.sort((a, b) {
        final dateOrder = a.data.compareTo(b.data);

        if (dateOrder != 0) {
          return dateOrder;
        }

        final timeOrder = a.horarioInicio.compareTo(b.horarioInicio);

        if (timeOrder != 0) {
          return timeOrder;
        }

        return a.id.compareTo(b.id);
      });

      if (!mounted) return;

      setState(() {
        _agendamentos = dados;

        if (_quadraId != 0 && !dados.any((a) => a.quadra == _quadraId)) {
          _quadraId = 0;
        }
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

  List<Agendamento> get _filteredBookings {
    return _agendamentos.where((agendamento) {
      final quadraValida = _quadraId == 0 || agendamento.quadra == _quadraId;

      final statusValido = _status.isEmpty || agendamento.status == _status;

      return quadraValida && statusValido;
    }).toList();
  }

  Future<void> _selectDate() async {
    if (_busy) return;

    final selected = await showDatePicker(
      context: context,
      initialDate: _dataInicio ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Selecionar data',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _dataInicio = _dateOnly(selected);
      _dataFim = _dateOnly(selected);
    });

    await _loadBookings();
  }

  Future<void> _selectPeriod() async {
    if (_busy) return;

    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Selecionar período',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _dataInicio = _dateOnly(selected.start);
      _dataFim = _dateOnly(selected.end);
    });

    await _loadBookings();
  }

  Future<void> _clearFilters() async {
    if (_busy) return;

    setState(() {
      _dataInicio = null;
      _dataFim = null;
      _quadraId = 0;
      _status = '';
    });

    await _loadBookings();
  }

  String get _periodLabel {
    final inicio = _dataInicio;
    final fim = _dataFim;

    if (inicio == null || fim == null) {
      return 'Todos os períodos';
    }

    if (inicio == fim) {
      return _formatDate(inicio);
    }

    return '${_formatDate(inicio)} até ${_formatDate(fim)}';
  }

  bool _isPast(Agendamento agendamento) {
    return _dateOnly(agendamento.data).isBefore(_dateOnly(DateTime.now()));
  }

  bool _canCancel(Agendamento agendamento) {
    final statusPermitido =
        agendamento.status == 'CONFIRMADO' || agendamento.status == 'PENDENTE';

    return statusPermitido && !_isPast(agendamento);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _cancelBooking(Agendamento agendamento) async {
    if (_busy || !_canCancel(agendamento)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancelar agendamento'),
          content: Text(
            'Deseja realmente cancelar o agendamento '
            '#${agendamento.id}?\n\n'
            'Cliente: ${agendamento.nomeCliente}\n'
            'Quadra: ${agendamento.quadraNome}\n'
            'Data: ${_formatDate(agendamento.data)}\n'
            'Horário: '
            '${_formatInterval(agendamento.horarioInicio)}\n\n'
            'O horário será liberado para novas reservas.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Voltar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Confirmar cancelamento'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    if (!_canCancel(agendamento)) return;

    setState(() {
      _cancelling = true;
    });

    try {
      await widget.service.cancelarAgendamentoProprietario(
        token: widget.token,
        id: agendamento.id,
      );

      if (!mounted) return;

      await _loadBookings();

      if (!mounted) return;

      _showMessage('Agendamento cancelado com sucesso!');
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _cancelling = false;
        });
      }
    }
  }

  Widget _summaryCard(String label, int value, IconData icon, Color color) {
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
                '$value',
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

  Widget _buildFilters() {
    final quadras = <int, String>{
      for (final agendamento in _agendamentos)
        agendamento.quadra: agendamento.quadraNome,
    };

    final quadrasOrdenadas = quadras.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtrar agendamentos',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            const SizedBox(height: 16),
            Text('Período: $_periodLabel'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _selectDate,
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Data específica'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _selectPeriod,
                  icon: const Icon(Icons.date_range),
                  label: const Text('Selecionar período'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 260,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Quadra'),
                      DropdownButton<int>(
                        isExpanded: true,
                        value: _quadraId,
                        items: [
                          const DropdownMenuItem<int>(
                            value: 0,
                            child: Text('Todas as quadras'),
                          ),
                          ...quadrasOrdenadas.map(
                            (quadra) => DropdownMenuItem<int>(
                              value: quadra.key,
                              child: Text(
                                quadra.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: _busy
                            ? null
                            : (value) {
                                if (value == null) return;

                                setState(() {
                                  _quadraId = value;
                                });
                              },
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status'),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: _status,
                        items: const [
                          DropdownMenuItem(
                            value: '',
                            child: Text('Todos os status'),
                          ),
                          DropdownMenuItem(
                            value: 'CONFIRMADO',
                            child: Text('Confirmado'),
                          ),
                          DropdownMenuItem(
                            value: 'PENDENTE',
                            child: Text('Pendente'),
                          ),
                          DropdownMenuItem(
                            value: 'CANCELADO',
                            child: Text('Cancelado'),
                          ),
                        ],
                        onChanged: _busy
                            ? null
                            : (value) {
                                if (value == null) return;

                                setState(() {
                                  _status = value;
                                });
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: _busy ? null : _clearFilters,
                  child: const Text('Limpar filtros'),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _loadBookings,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                  ),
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

  Color _statusColor(String status) {
    switch (status) {
      case 'CONFIRMADO':
        return _green;
      case 'CANCELADO':
        return _red;
      case 'PENDENTE':
        return const Color(0xFF8A6100);
      default:
        return Colors.grey;
    }
  }

  Widget _bookingCard(Agendamento agendamento) {
    final statusColor = _statusColor(agendamento.status);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Agendamento #${agendamento.id}',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: _green,
                  ),
                ),
                Chip(
                  label: Text(agendamento.status),
                  labelStyle: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Cliente: ${agendamento.nomeCliente}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Telefone: ${agendamento.telefoneCliente}'),
            const SizedBox(height: 6),
            Text('Quadra: ${agendamento.quadraNome}'),
            const SizedBox(height: 6),
            Text('Data: ${_formatDate(agendamento.data)}'),
            const SizedBox(height: 6),
            Text(
              'Horário: '
              '${_formatInterval(agendamento.horarioInicio)}',
            ),
            if (_isPast(agendamento)) ...[
              const SizedBox(height: 12),
              const Text(
                'Agendamento de data passada — '
                'somente para consulta.',
                style: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (_canCancel(agendamento)) ...[
              const SizedBox(height: 12),
              const Divider(),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _cancelBooking(agendamento),
                  style: OutlinedButton.styleFrom(foregroundColor: _red),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancelar agendamento'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _emptyMessage() {
    if (_quadraId != 0 || _status.isNotEmpty) {
      return 'Não há agendamentos para os filtros selecionados.';
    }

    if (_dataInicio != null && _dataInicio == _dataFim) {
      return 'Não há agendamentos para a data selecionada.';
    }

    if (_dataInicio != null || _dataFim != null) {
      return 'Não há agendamentos para o período selecionado.';
    }

    return 'Nenhum agendamento encontrado.';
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
                onPressed: _busy ? null : _loadBookings,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final agendamentos = _filteredBookings;

    final confirmados = agendamentos
        .where((a) => a.status == 'CONFIRMADO')
        .length;

    final cancelados = agendamentos
        .where((a) => a.status == 'CANCELADO')
        .length;

    final pendentes = agendamentos.where((a) => a.status == 'PENDENTE').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _summaryCard(
              'Agendamentos',
              agendamentos.length,
              Icons.calendar_month,
              _green,
            ),
            _summaryCard(
              'Confirmados',
              confirmados,
              Icons.check_circle_outline,
              _green,
            ),
            _summaryCard('Cancelados', cancelados, Icons.cancel_outlined, _red),
            _summaryCard(
              'Pendentes',
              pendentes,
              Icons.schedule,
              const Color(0xFF8A6100),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (agendamentos.isEmpty)
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(_emptyMessage(), textAlign: TextAlign.center),
              ),
            ),
          )
        else
          ...agendamentos.map(_bookingCard),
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
              'Gerenciamento de agendamentos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Consulte e gerencie as reservas das quadras.'),
            const SizedBox(height: 24),
            _buildFilters(),
            const SizedBox(height: 20),
            if (_cancelling) const LinearProgressIndicator(),
            _buildResults(),
          ],
        ),
      ),
    );
  }
}

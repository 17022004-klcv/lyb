import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/movimiento_capital.dart';
import '../state/finanzas_controller.dart';

const _tipoMateriales = 'compra_insumo';
const _tipoOperativo = 'gasto_operativo';

String _formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year}';
}

String _etiquetaTipo(String tipo) {
  return tipo == _tipoMateriales ? 'Materiales / insumos' : 'Gasto operativo';
}

IconData _iconoTipo(String tipo) {
  return tipo == _tipoMateriales
      ? Icons.inventory_2_outlined
      : Icons.receipt_long_outlined;
}

class GastosPage extends StatelessWidget {
  const GastosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final finanzasCtrl = context.watch<FinanzasController>();
    final gastos = finanzasCtrl.movimientos.where((m) => m.esGasto).toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    final total = gastos.fold<double>(0, (acc, gasto) => acc + gasto.monto);
    final totalMateriales = gastos
        .where((gasto) => gasto.esCompraInsumo)
        .fold<double>(0, (acc, gasto) => acc + gasto.monto);
    final totalOperativos = gastos
        .where((gasto) => gasto.esGastoOperativo)
        .fold<double>(0, (acc, gasto) => acc + gasto.monto);

    return Scaffold(
      appBar: AppBar(title: const Text('Gastos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioGasto(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo gasto'),
      ),
      body: finanzasCtrl.cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
              children: [
                _ResumenGastosCard(
                  total: total,
                  totalMateriales: totalMateriales,
                  totalOperativos: totalOperativos,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Movimientos',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${gastos.length} registro${gastos.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (gastos.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'Aún no hay gastos registrados. Agrega compras de materiales o gastos operativos.',
                      ),
                    ),
                  )
                else
                  ...gastos.map(
                    (gasto) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _GastoItem(gasto: gasto),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _mostrarFormularioGasto(BuildContext context) async {
    final descripcionCtrl = TextEditingController();
    final montoCtrl = TextEditingController();
    String tipo = _tipoMateriales;
    DateTime fecha = DateTime.now();
    String? error;
    bool guardando = false;

    final guardado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Registrar gasto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo de gasto'),
                  items: const [
                    DropdownMenuItem(
                      value: _tipoMateriales,
                      child: Text('Materiales / insumos'),
                    ),
                    DropdownMenuItem(
                      value: _tipoOperativo,
                      child: Text('Gasto operativo'),
                    ),
                  ],
                  onChanged: guardando
                      ? null
                      : (valor) {
                          if (valor != null) {
                            setDialogState(() => tipo = valor);
                          }
                        },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descripcionCtrl,
                  enabled: !guardando,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (ej. parafina, empaque, envío)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: montoCtrl,
                  enabled: !guardando,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Monto (\$)',
                    prefixText: '\$ ',
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: guardando
                      ? null
                      : () async {
                          final seleccionada = await showDatePicker(
                            context: dialogContext,
                            initialDate: fecha,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (seleccionada != null) {
                            setDialogState(() => fecha = seleccionada);
                          }
                        },
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Fecha'),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatearFecha(fecha)),
                        const Icon(Icons.calendar_today_outlined, size: 18),
                      ],
                    ),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(dialogContext).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: guardando ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: guardando
                  ? null
                  : () async {
                      final monto =
                          double.tryParse(
                            montoCtrl.text.trim().replaceAll(',', '.'),
                          ) ??
                          0;
                      if (monto <= 0) {
                        setDialogState(
                          () => error = 'Ingresa un monto mayor a 0.',
                        );
                        return;
                      }

                      setDialogState(() {
                        guardando = true;
                        error = null;
                      });

                      final descripcion = descripcionCtrl.text.trim();
                      final movimiento = MovimientoCapital(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        tipo: tipo,
                        descripcion: descripcion.isEmpty
                            ? (tipo == _tipoMateriales
                                  ? 'Compra de materiales'
                                  : 'Gasto operativo')
                            : descripcion,
                        monto: monto,
                        fecha: fecha,
                      );

                      try {
                        await context
                            .read<FinanzasController>()
                            .registrarMovimiento(movimiento);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            guardando = false;
                            error = 'No se pudo guardar: $e';
                          });
                        }
                      }
                    },
              child: guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    descripcionCtrl.dispose();
    montoCtrl.dispose();

    if (guardado == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gasto registrado correctamente.')),
      );
    }
  }
}

class _ResumenGastosCard extends StatelessWidget {
  final double total;
  final double totalMateriales;
  final double totalOperativos;

  const _ResumenGastosCard({
    required this.total,
    required this.totalMateriales,
    required this.totalOperativos,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  'Gastos del taller',
                  style: TextStyle(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: TextStyle(
                color: colorScheme.onSecondaryContainer,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Compras de materiales y gastos operativos.',
              style: TextStyle(
                color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MiniTotal(
                    etiqueta: 'Materiales',
                    valor: totalMateriales,
                    icono: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniTotal(
                    etiqueta: 'Operativos',
                    valor: totalOperativos,
                    icono: Icons.receipt_long_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTotal extends StatelessWidget {
  final String etiqueta;
  final double valor;
  final IconData icono;

  const _MiniTotal({
    required this.etiqueta,
    required this.valor,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 16, color: colorScheme.secondary),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  etiqueta,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '\$${valor.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _GastoItem extends StatelessWidget {
  final MovimientoCapital gasto;

  const _GastoItem({required this.gasto});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.errorContainer,
          child: Icon(
            _iconoTipo(gasto.tipo),
            color: colorScheme.onErrorContainer,
            size: 20,
          ),
        ),
        title: Text(
          gasto.descripcion,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${_etiquetaTipo(gasto.tipo)} • ${_formatearFecha(gasto.fecha)}',
        ),
        trailing: Text(
          '-\$${gasto.monto.toStringAsFixed(2)}',
          style: TextStyle(
            color: colorScheme.error,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

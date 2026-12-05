import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/movimiento_capital.dart';
import '../state/finanzas_controller.dart';

class ResumenPage extends StatelessWidget {
  const ResumenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final finanzas = context.watch<FinanzasController>();
    final balance = finanzas.balance;

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen e Inversión')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogoMovimiento(context),
        icon: const Icon(Icons.account_balance_wallet),
        label: const Text('Aporte / Gasto'),
      ),
      body: finanzas.cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _metricCard(
                  context,
                  titulo: 'Inversión Total',
                  valor: '\$${balance.inversionTotal.toStringAsFixed(2)}',
                ),
                _metricCard(
                  context,
                  titulo: 'Ganancia Acumulada (Ventas)',
                  valor: '\$${balance.gananciaAcumulada.toStringAsFixed(2)}',
                ),
                _metricCard(
                  context,
                  titulo: 'Balance de Recuperación',
                  valor: '\$${balance.balanceRecuperacion.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 16),
                Text(
                  'Últimas ventas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...finanzas.ventas
                    .take(10)
                    .map(
                      (v) => ListTile(
                        dense: true,
                        title: Text('${v.nombreProducto} x${v.cantidad}'),
                        subtitle: Text(
                          'Costo cong.: \$${v.costoUnitarioCongelado.toStringAsFixed(2)} • Margen: ${v.margenPorcentaje.toStringAsFixed(1)}%',
                        ),
                        trailing: Text(
                          '+\$${v.gananciaTotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }

  Widget _metricCard(
    BuildContext context, {
    required String titulo,
    required String valor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(titulo),
        trailing: Text(
          valor,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _mostrarDialogoMovimiento(BuildContext context) async {
    String tipo = 'inversion';
    final descCtrl = TextEditingController();
    final montoCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Registrar movimiento'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: tipo,
                items: const [
                  DropdownMenuItem(
                    value: 'inversion',
                    child: Text('Inversión / Aporte'),
                  ),
                  DropdownMenuItem(
                    value: 'compra_insumo',
                    child: Text('Compra de insumo'),
                  ),
                  DropdownMenuItem(
                    value: 'gasto_operativo',
                    child: Text('Gasto operativo'),
                  ),
                ],
                onChanged: (val) => setState(() => tipo = val ?? 'inversion'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                controller: montoCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Monto (\$)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final monto =
                    double.tryParse(montoCtrl.text.replaceAll(',', '.')) ?? 0.0;
                if (monto <= 0) return;

                final mov = MovimientoCapital(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  tipo: tipo,
                  descripcion: descCtrl.text.trim().isEmpty
                      ? tipo
                      : descCtrl.text.trim(),
                  monto: monto,
                  fecha: DateTime.now(),
                );
                await context.read<FinanzasController>().registrarMovimiento(
                  mov,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}

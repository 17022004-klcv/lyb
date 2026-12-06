import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/venta.dart';
import '../state/finanzas_controller.dart';

class VentasPage extends StatelessWidget {
  const VentasPage({super.key});

  String _formatearFecha(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final h = fecha.hour.toString().padLeft(2, '0');
    final min = fecha.minute.toString().padLeft(2, '0');
    return '$d/$m/${fecha.year}  $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final finanzasCtrl = context.watch<FinanzasController>();
    final ventas = List<Venta>.from(finanzasCtrl.ventas)
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de ventas')),
      body: ventas.isEmpty
          ? const Center(child: Text('Aún no hay ventas registradas.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: ventas.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final v = ventas[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      '${v.nombreProducto}  ×${v.cantidad}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${_formatearFecha(v.fecha)}  •  Total: \$${v.totalVenta.toStringAsFixed(2)}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Ganancia',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          '\$${v.gananciaTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: v.gananciaTotal >= 0
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

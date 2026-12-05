import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/producto.dart';
import '../state/finanzas_controller.dart';
import '../state/insumos_controller.dart';
import '../state/productos_controller.dart';
import '../widgets/producto_card_widget.dart';
import '../widgets/producto_form_dialog.dart';

class ProductosPage extends StatelessWidget {
  const ProductosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productosCtrl = context.watch<ProductosController>();
    final insumosPorId = context.watch<InsumosController>().insumosPorId;

    return Scaffold(
      appBar: AppBar(title: const Text('Velas y Jabones')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const ProductoFormDialog(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: productosCtrl.cargando
          ? const Center(child: CircularProgressIndicator())
          : productosCtrl.productos.isEmpty
          ? const Center(
              child: Text(
                'Aún no hay productos. Crea tu primera vela o jabón.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 84, top: 8),
              itemCount: productosCtrl.productos.length,
              itemBuilder: (context, index) {
                final producto = productosCtrl.productos[index];
                final finanzas = productosCtrl.finanzasDe(
                  producto,
                  insumosPorId,
                );

                return ProductoCardWidget(
                  producto: producto,
                  finanzas: finanzas,
                  onEditar: () => showDialog(
                    context: context,
                    builder: (_) =>
                        ProductoFormDialog(productoExistente: producto),
                  ),
                  onVender: () => _mostrarDialogoVenta(context, producto),
                );
              },
            ),
    );
  }

  Future<void> _mostrarDialogoVenta(
    BuildContext context,
    Producto producto,
  ) async {
    final cantidadCtrl = TextEditingController(text: '1');
    final precioCobradoCtrl = TextEditingController(
      text: producto.precioVenta.toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Vender ${producto.nombre}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cantidadCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad vendida'),
            ),
            TextField(
              controller: precioCobradoCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Precio cobrado por unidad (\$)',
              ),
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
              final cantidad = int.tryParse(cantidadCtrl.text.trim()) ?? 0;
              final precioCobrado =
                  double.tryParse(
                    precioCobradoCtrl.text.replaceAll(',', '.'),
                  ) ??
                  producto.precioVenta;
              if (cantidad <= 0) return;

              final insumosPorId = context
                  .read<InsumosController>()
                  .insumosPorId;
              await context.read<FinanzasController>().venderProducto(
                idVenta: DateTime.now().millisecondsSinceEpoch.toString(),
                producto: producto,
                insumosPorId: insumosPorId,
                cantidad: cantidad,
                precioUnitarioOverride: precioCobrado,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Registrar venta'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/producto.dart';
import '../state/finanzas_controller.dart';
import '../state/insumos_controller.dart';
import '../state/productos_controller.dart';
import '../widgets/producto_card_widget.dart';

class ProductosPage extends StatelessWidget {
  const ProductosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productosCtrl = context.watch<ProductosController>();
    final insumosPorId = context.watch<InsumosController>().insumosPorId;

    return Scaffold(
      appBar: AppBar(title: const Text('Velas y Jabones')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioProducto(context),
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
                  onEditar: () =>
                      _mostrarFormularioProducto(context, existente: producto),
                  onVender: () => _mostrarDialogoVenta(context, producto),
                );
              },
            ),
    );
  }

  Future<void> _mostrarFormularioProducto(
    BuildContext context, {
    Producto? existente,
  }) async {
    final nombreCtrl = TextEditingController(text: existente?.nombre ?? '');
    final categoriaCtrl = TextEditingController(
      text: existente?.categoria ?? 'vela',
    );
    final precioCtrl = TextEditingController(
      text: existente != null ? existente.precioVenta.toString() : '',
    );
    final extraCtrl = TextEditingController(
      text: existente != null ? existente.costosExtra.toString() : '0',
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existente == null ? 'Nuevo producto' : 'Editar producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej. Vela Lavanda 8oz)',
                ),
              ),
              TextField(
                controller: categoriaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Categoría (vela, jabon, etc.)',
                ),
              ),
              TextField(
                controller: precioCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio de venta (\$)',
                ),
              ),
              TextField(
                controller: extraCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Costos extra por unidad (\$)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final nombre = nombreCtrl.text.trim();
              if (nombre.isEmpty) return;

              final categoria = categoriaCtrl.text.trim().isEmpty
                  ? 'vela'
                  : categoriaCtrl.text.trim().toLowerCase();
              final precio =
                  double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0.0;
              final extra =
                  double.tryParse(extraCtrl.text.replaceAll(',', '.')) ?? 0.0;

              final id =
                  existente?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString();
              final producto = Producto(
                id: id,
                nombre: nombre,
                categoria: categoria,
                imagenUrl: existente?.imagenUrl,
                precioVenta: precio,
                costosExtra: extra,
                receta: existente?.receta ?? const [],
                margenReferencia: existente?.margenReferencia,
              );

              await context.read<ProductosController>().guardarProducto(
                producto,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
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

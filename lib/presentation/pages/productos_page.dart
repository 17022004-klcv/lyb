import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/producto.dart';
import '../state/finanzas_controller.dart';
import '../state/insumos_controller.dart';
import '../state/productos_controller.dart';
import '../widgets/producto_form_dialog.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  String _textoBusqueda = '';

  @override
  void initState() {
    super.initState();
    _busquedaCtrl.addListener(() {
      setState(() => _textoBusqueda = _busquedaCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<Producto> _filtrarProductos(List<Producto> productos) {
    if (_textoBusqueda.isEmpty) return productos;
    return productos.where((p) {
      final coincideNombre = p.nombre.toLowerCase().contains(_textoBusqueda);
      final coincideCategoria = p.categoria.toLowerCase().contains(
        _textoBusqueda,
      );
      return coincideNombre || coincideCategoria;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final productosCtrl = context.watch<ProductosController>();
    final productosFiltrados = _filtrarProductos(productosCtrl.productos);
    final theme = Theme.of(context);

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
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: TextField(
                    controller: _busquedaCtrl,
                    decoration: InputDecoration(
                      hintText: 'Buscar vela, jabón o categoría...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _textoBusqueda.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => _busquedaCtrl.clear(),
                            )
                          : null,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: productosFiltrados.isEmpty
                      ? Center(
                          child: Text(
                            productosCtrl.productos.isEmpty
                                ? 'Aún no hay productos. Crea tu primera vela o jabón.'
                                : 'No se encontraron productos para "$_textoBusqueda".',
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 88),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.92,
                              ),
                          itemCount: productosFiltrados.length,
                          itemBuilder: (context, index) {
                            final producto = productosFiltrados[index];
                            return _ProductoGridTile(
                              producto: producto,
                              badgeColor: theme.colorScheme.primary,
                              onEditar: () => showDialog(
                                context: context,
                                builder: (_) => ProductoFormDialog(
                                  productoExistente: producto,
                                ),
                              ),
                              onVender: () =>
                                  _mostrarDialogoVenta(context, producto),
                            );
                          },
                        ),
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
      text: producto.precioVenta.toStringAsFixed(2),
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

class _ProductoGridTile extends StatelessWidget {
  final Producto producto;
  final Color badgeColor;
  final VoidCallback onEditar;
  final VoidCallback onVender;

  const _ProductoGridTile({
    required this.producto,
    required this.badgeColor,
    required this.onEditar,
    required this.onVender,
  });

  @override
  Widget build(BuildContext context) {
    final tieneFoto =
        producto.imagenUrl != null && producto.imagenUrl!.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          tieneFoto
              ? Image.network(
                  producto.imagenUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _PlaceholderFoto(),
                )
              : const _PlaceholderFoto(),

          // Badge inferior izquierdo con el precio de venta
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '\$${producto.precioVenta.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),

          // Menú de 3 puntos arriba a la derecha: Vender o Editar
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                  size: 20,
                ),
                onSelected: (opcion) {
                  if (opcion == 'vender') {
                    onVender();
                  } else if (opcion == 'editar') {
                    onEditar();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'vender',
                    child: Row(
                      children: [
                        Icon(Icons.point_of_sale, size: 18),
                        SizedBox(width: 8),
                        Text('Vender'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'editar',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderFoto extends StatelessWidget {
  const _PlaceholderFoto();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.photo_outlined, size: 42, color: Colors.grey),
      ),
    );
  }
}

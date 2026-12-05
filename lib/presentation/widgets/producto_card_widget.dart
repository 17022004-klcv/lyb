import 'package:flutter/material.dart';
import '../../domain/entities/producto.dart';
import '../../domain/usecases/calcular_finanzas_producto.dart';
import 'margen_badge_widget.dart';

class ProductoCardWidget extends StatelessWidget {
  final Producto producto;
  final ResumenFinancieroProducto finanzas;
  final VoidCallback? onEditar;
  final VoidCallback? onVender;

  const ProductoCardWidget({
    super.key,
    required this.producto,
    required this.finanzas,
    this.onEditar,
    this.onVender,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 72,
                height: 72,
                child:
                    producto.imagenUrl != null && producto.imagenUrl!.isNotEmpty
                    ? Image.network(
                        producto.imagenUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder(context),
                      )
                    : _placeholder(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          producto.nombre,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Chip(
                        label: Text(producto.categoria.toUpperCase()),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Venta: \$${producto.precioVenta.toStringAsFixed(2)}  •  Costo: \$${finanzas.costoUnitarioTotal.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  MargenBadgeWidget(
                    gananciaUnitaria: finanzas.gananciaUnitaria,
                    margenPorcentaje: finanzas.margenPorcentaje,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onEditar != null)
                        TextButton.icon(
                          onPressed: onEditar,
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Editar'),
                        ),
                      if (onVender != null)
                        FilledButton.tonalIcon(
                          onPressed: onVender,
                          icon: const Icon(Icons.point_of_sale, size: 18),
                          label: const Text('Vender'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.inventory_2_outlined,
        size: 32,
        color: colorScheme.primary.withValues(alpha: 0.45),
      ),
    );
  }
}

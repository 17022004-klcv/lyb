import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/insumo.dart';
import '../../domain/entities/item_receta.dart';
import '../../domain/entities/producto.dart';
import '../../domain/usecases/calcular_finanzas_producto.dart';
import '../state/insumos_controller.dart';
import '../state/productos_controller.dart';
import 'margen_badge_widget.dart';

class ProductoFormDialog extends StatefulWidget {
  final Producto? productoExistente;

  const ProductoFormDialog({super.key, this.productoExistente});

  @override
  State<ProductoFormDialog> createState() => _ProductoFormDialogState();
}

class _ProductoFormDialogState extends State<ProductoFormDialog> {
  final ImagePicker _picker = ImagePicker();
  final CalcularFinanzasProducto _calculador = CalcularFinanzasProducto();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _categoriaCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _extraCtrl;

  late List<ItemReceta> _receta;
  String? _imagenUrlActual;
  File? _imagenNuevaLocal;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.productoExistente;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _categoriaCtrl = TextEditingController(text: p?.categoria ?? 'vela');
    _precioCtrl = TextEditingController(
      text: p != null ? p.precioVenta.toString() : '',
    );
    _extraCtrl = TextEditingController(
      text: p != null ? p.costosExtra.toString() : '0',
    );
    _receta = List<ItemReceta>.from(p?.receta ?? const []);
    _imagenUrlActual = p?.imagenUrl;

    _precioCtrl.addListener(_refrescar);
    _extraCtrl.addListener(_refrescar);
  }

  void _refrescar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _precioCtrl.removeListener(_refrescar);
    _extraCtrl.removeListener(_refrescar);
    _nombreCtrl.dispose();
    _categoriaCtrl.dispose();
    _precioCtrl.dispose();
    _extraCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen(ImageSource origen) async {
    final picked = await _picker.pickImage(
      source: origen,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked == null) return;
    setState(() {
      _imagenNuevaLocal = File(picked.path);
    });
  }

  Future<void> _agregarItemReceta(List<Insumo> insumosDisponibles) async {
    if (insumosDisponibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero registra al menos un insumo.')),
      );
      return;
    }

    String insumoSeleccionadoId = insumosDisponibles.first.id;
    final cantidadCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Agregar insumo a la receta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: insumoSeleccionadoId,
                decoration: const InputDecoration(labelText: 'Insumo'),
                items: insumosDisponibles
                    .map(
                      (ins) => DropdownMenuItem(
                        value: ins.id,
                        child: Text('${ins.nombre} (${ins.unidad})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => insumoSeleccionadoId = val);
                  }
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cantidadCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Cantidad en unidad base del insumo',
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
              onPressed: () {
                final cant =
                    double.tryParse(cantidadCtrl.text.replaceAll(',', '.')) ??
                    0.0;
                if (cant <= 0) return;

                setState(() {
                  final idx = _receta.indexWhere(
                    (r) => r.insumoId == insumoSeleccionadoId,
                  );
                  if (idx >= 0) {
                    final anterior = _receta[idx];
                    _receta[idx] = ItemReceta(
                      insumoId: anterior.insumoId,
                      cantidad: anterior.cantidad + cant,
                    );
                  } else {
                    _receta.add(
                      ItemReceta(
                        insumoId: insumoSeleccionadoId,
                        cantidad: cant,
                      ),
                    );
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final nombre = _nombreCtrl.text.trim();
    if (nombre.isEmpty || _guardando) return;

    setState(() => _guardando = true);
    try {
      final productosCtrl = context.read<ProductosController>();
      String? urlFinal = _imagenUrlActual;

      if (_imagenNuevaLocal != null) {
        urlFinal = await productosCtrl.subirImagen(_imagenNuevaLocal);
      }

      final categoria = _categoriaCtrl.text.trim().isEmpty
          ? 'vela'
          : _categoriaCtrl.text.trim().toLowerCase();
      final precioVenta =
          double.tryParse(_precioCtrl.text.replaceAll(',', '.')) ?? 0.0;
      final costosExtra =
          double.tryParse(_extraCtrl.text.replaceAll(',', '.')) ?? 0.0;

      final id =
          widget.productoExistente?.id ??
          DateTime.now().millisecondsSinceEpoch.toString();

      final producto = Producto(
        id: id,
        nombre: nombre,
        categoria: categoria,
        imagenUrl: urlFinal,
        precioVenta: precioVenta,
        costosExtra: costosExtra,
        receta: _receta,
        margenReferencia: widget.productoExistente?.margenReferencia,
      );

      await productosCtrl.guardarProducto(producto);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final insumosCtrl = context.watch<InsumosController>();
    final insumosPorId = insumosCtrl.insumosPorId;

    final borrador = Producto(
      id: widget.productoExistente?.id ?? 'draft',
      nombre: _nombreCtrl.text,
      categoria: _categoriaCtrl.text.isEmpty ? 'vela' : _categoriaCtrl.text,
      imagenUrl: _imagenUrlActual,
      precioVenta:
          double.tryParse(_precioCtrl.text.replaceAll(',', '.')) ?? 0.0,
      costosExtra: double.tryParse(_extraCtrl.text.replaceAll(',', '.')) ?? 0.0,
      receta: _receta,
    );

    final resumen = _calculador(producto: borrador, insumosPorId: insumosPorId);

    return AlertDialog(
      title: Text(
        widget.productoExistente == null ? 'Nuevo producto' : 'Editar producto',
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Vista previa de imagen + botones galería/cámara
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: _imagenNuevaLocal != null
                          ? Image.file(_imagenNuevaLocal!, fit: BoxFit.cover)
                          : (_imagenUrlActual != null &&
                                _imagenUrlActual!.isNotEmpty)
                          ? Image.network(_imagenUrlActual!, fit: BoxFit.cover)
                          : Container(
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.photo_outlined,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _guardando
                              ? null
                              : () => _seleccionarImagen(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library, size: 16),
                          label: const Text('Galería'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _guardando
                              ? null
                              : () => _seleccionarImagen(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt, size: 16),
                          label: const Text('Cámara'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej. Vela Vainilla 6oz)',
                ),
              ),
              TextField(
                controller: _categoriaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Categoría (vela, jabon, etc.)',
                ),
              ),
              TextField(
                controller: _precioCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio de venta (\$)',
                ),
              ),
              TextField(
                controller: _extraCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Costos extra por unidad (\$)',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Receta', style: Theme.of(context).textTheme.titleSmall),
                  TextButton.icon(
                    onPressed: _guardando
                        ? null
                        : () => _agregarItemReceta(insumosCtrl.insumos),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Insumo'),
                  ),
                ],
              ),
              if (_receta.isEmpty)
                const Text(
                  'Sin ingredientes aún (puedes dejarla así o agregar insumos).',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                )
              else
                ...List.generate(_receta.length, (i) {
                  final item = _receta[i];
                  final insumo = insumosPorId[item.insumoId];
                  final costoItem = insumo != null
                      ? item.cantidad * insumo.precioUnitario
                      : 0.0;

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(insumo?.nombre ?? 'Insumo no encontrado'),
                    subtitle: Text(
                      '${item.cantidad} ${insumo?.unidad ?? ''}  •  \$${costoItem.toStringAsFixed(2)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => setState(() => _receta.removeAt(i)),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              Text(
                'Costo unitario estimado: \$${resumen.costoUnitarioTotal.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              MargenBadgeWidget(
                gananciaUnitaria: resumen.gananciaUnitaria,
                margenPorcentaje: resumen.margenPorcentaje,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardando ? null : _guardar,
          child: Text(_guardando ? 'Guardando...' : 'Guardar'),
        ),
      ],
    );
  }
}

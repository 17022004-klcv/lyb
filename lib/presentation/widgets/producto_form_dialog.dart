import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/utils/unit_conversions.dart';
import '../../domain/entities/insumo.dart';
import '../../domain/entities/item_receta.dart';
import '../../domain/entities/producto.dart';
import '../../domain/usecases/calcular_finanzas_producto.dart';
import '../state/insumos_controller.dart';
import '../state/productos_controller.dart';
import 'margen_badge_widget.dart';

class _OpcionPrecioSugerido {
  final String nivel;
  final double margenObjetivoPct;
  final double precioBase;
  final double precioRedondeado;
  final double pasoRedondeo;
  final double gananciaReal;
  final double margenRealPct;

  const _OpcionPrecioSugerido({
    required this.nivel,
    required this.margenObjetivoPct,
    required this.precioBase,
    required this.precioRedondeado,
    required this.pasoRedondeo,
    required this.gananciaReal,
    required this.margenRealPct,
  });
}

class ProductoFormDialog extends StatefulWidget {
  final Producto? productoExistente;

  const ProductoFormDialog({super.key, this.productoExistente});

  @override
  State<ProductoFormDialog> createState() => _ProductoFormDialogState();
}

class _ProductoFormDialogState extends State<ProductoFormDialog> {
  static const List<String> _unidadesDisponibles = [
    'g',
    'oz',
    'lb',
    'kg',
    'ml',
    'l',
    'fl_oz',
    'unidad',
  ];

  // Tono rosita para los inputs y tono suave para el fondo del diálogo
  static const Color _rositaInput = Color(0xFFFCE4EC);
  static const Color _bordeRosita = Color(0xFFF48FB1);
  static const Color _fondoDialogo = Color(0xFFF7F5F6);

  final ImagePicker _picker = ImagePicker();
  final CalcularFinanzasProducto _calculador = CalcularFinanzasProducto();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _categoriaCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _extraCtrl;

  late List<ItemReceta> _receta;
  String? _imagenUrlActual;
  File? _imagenNuevaLocal;
  double _pasoRedondeo = 0.25; // 0.25 o 0.50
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

  InputDecoration _decoracionInput({
    required String labelText,
    String? helperText,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    return InputDecoration(
      labelText: labelText,
      helperText: helperText,
      filled: true,
      fillColor: _rositaInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _bordeRosita),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _bordeRosita),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.8),
      ),
    );
  }

  double _redondearAlPaso(double valor, double paso) {
    if (paso <= 0) return (valor * 100).round() / 100.0;
    final escalado = (valor / paso) - 1e-9;
    return (escalado.ceil() * paso * 100).round() / 100.0;
  }

  List<_OpcionPrecioSugerido> _construirNiveles(double costoUnitarioTotal) {
    if (costoUnitarioTotal <= 0) return const [];

    const niveles = [
      (nombre: 'Económico', margen: 40.0, divisor: 0.60),
      (nombre: 'Estándar', margen: 50.0, divisor: 0.50),
      (nombre: 'Detalle', margen: 60.0, divisor: 0.40),
    ];

    return niveles.map((n) {
      final precioBaseExacto = costoUnitarioTotal / n.divisor;
      final precioRed = _redondearAlPaso(precioBaseExacto, _pasoRedondeo);
      final gananciaReal = precioRed - costoUnitarioTotal;
      final margenRealPct = precioRed > 0
          ? (gananciaReal / precioRed) * 100.0
          : 0.0;

      return _OpcionPrecioSugerido(
        nivel: n.nombre,
        margenObjetivoPct: n.margen,
        precioBase: (precioBaseExacto * 100).round() / 100.0,
        precioRedondeado: precioRed,
        pasoRedondeo: _pasoRedondeo,
        gananciaReal: gananciaReal,
        margenRealPct: margenRealPct,
      );
    }).toList();
  }

  void _aplicarPrecio(double precio) {
    _precioCtrl.text = precio.toStringAsFixed(2);
    _precioCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: _precioCtrl.text.length),
    );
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

    Insumo insumoSeleccionado = insumosDisponibles.first;
    String unidadEntrada =
        _unidadesDisponibles.contains(insumoSeleccionado.unidad)
        ? insumoSeleccionado.unidad
        : 'g';
    final cantidadCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: _fondoDialogo,
          title: const Text('Agregar insumo a la receta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: insumoSeleccionado.id,
                decoration: _decoracionInput(labelText: 'Insumo'),
                items: insumosDisponibles
                    .map(
                      (ins) => DropdownMenuItem(
                        value: ins.id,
                        child: Text('${ins.nombre} (${ins.unidad})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  final encontrado = insumosDisponibles.firstWhere(
                    (i) => i.id == val,
                  );
                  setModalState(() {
                    insumoSeleccionado = encontrado;
                    unidadEntrada =
                        _unidadesDisponibles.contains(encontrado.unidad)
                        ? encontrado.unidad
                        : 'g';
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: unidadEntrada,
                decoration: _decoracionInput(labelText: 'Unidad de medida'),
                items: _unidadesDisponibles
                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => unidadEntrada = val);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: cantidadCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoracionInput(
                  labelText: 'Cantidad en $unidadEntrada',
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
                final cantIngresada =
                    double.tryParse(cantidadCtrl.text.replaceAll(',', '.')) ??
                    0.0;
                if (cantIngresada <= 0) return;

                final convertido = UnitConversions.convertir(
                  valor: cantIngresada,
                  desde: unidadEntrada,
                  hacia: insumoSeleccionado.unidad,
                );

                final cantidadEnUnidadBase = convertido ?? cantIngresada;
                if (convertido == null &&
                    unidadEntrada != insumoSeleccionado.unidad) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'No se pudo convertir de $unidadEntrada a ${insumoSeleccionado.unidad}; se usó el valor directo.',
                      ),
                    ),
                  );
                }

                setState(() {
                  final idx = _receta.indexWhere(
                    (r) => r.insumoId == insumoSeleccionado.id,
                  );
                  if (idx >= 0) {
                    final anterior = _receta[idx];
                    _receta[idx] = ItemReceta(
                      insumoId: anterior.insumoId,
                      cantidad: anterior.cantidad + cantidadEnUnidadBase,
                    );
                  } else {
                    _receta.add(
                      ItemReceta(
                        insumoId: insumoSeleccionado.id,
                        cantidad: cantidadEnUnidadBase,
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
    final niveles = _construirNiveles(resumen.costoUnitarioTotal);

    return AlertDialog(
      backgroundColor: _fondoDialogo,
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
                              color: _rositaInput,
                              child: Icon(
                                Icons.photo_outlined,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.55),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
              const SizedBox(height: 16),
              TextField(
                controller: _nombreCtrl,
                decoration: _decoracionInput(
                  labelText: 'Nombre (ej. Vela Vainilla 6oz)',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _categoriaCtrl,
                decoration: _decoracionInput(
                  labelText: 'Categoría (vela, jabon, etc.)',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _extraCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoracionInput(
                  labelText: 'Envase / empaque / extras por unidad (\$)',
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Receta (1 unidad)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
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
                Text(
                  'Sin ingredientes aún (puedes dejarla así o agregar insumos).',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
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
                      '${item.cantidad.toStringAsFixed(4)} ${insumo?.unidad ?? ''}  •  \$${costoItem.toStringAsFixed(2)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => setState(() => _receta.removeAt(i)),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              Text(
                'Costo unitario total (C): \$${resumen.costoUnitarioTotal.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (niveles.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Redondeo práctico:',
                      style: TextStyle(fontSize: 12),
                    ),
                    SegmentedButton<double>(
                      segments: const [
                        ButtonSegment(value: 0.25, label: Text('\$0.25')),
                        ButtonSegment(value: 0.50, label: Text('\$0.50')),
                      ],
                      selected: {_pasoRedondeo},
                      onSelectionChanged: (sel) {
                        setState(() => _pasoRedondeo = sel.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...niveles.map(
                  (op) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      title: Text(
                        '${op.nivel} (${op.margenObjetivoPct.toStringAsFixed(1)}%): \$${op.precioRedondeado.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Base: \$${op.precioBase.toStringAsFixed(2)}  •  Ganancia real: \$${op.gananciaReal.toStringAsFixed(2)} (${op.margenRealPct.toStringAsFixed(1)}%)',
                      ),
                      trailing: TextButton(
                        onPressed: () => _aplicarPrecio(op.precioRedondeado),
                        child: const Text('Usar'),
                      ),
                      onTap: () => _aplicarPrecio(op.precioRedondeado),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _precioCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoracionInput(
                  labelText: 'Precio de venta final (\$)',
                  helperText:
                      'Toca un nivel sugerido o escribe el precio manualmente',
                ),
              ),
              const SizedBox(height: 12),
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

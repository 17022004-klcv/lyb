import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../domain/entities/insumo.dart';
import '../../domain/entities/producto.dart';
import '../../domain/repositories/imagen_repository.dart';
import '../../domain/repositories/producto_repository.dart';
import '../../domain/usecases/calcular_finanzas_producto.dart';

class ProductosController extends ChangeNotifier {
  final ProductoRepository _productoRepository;
  final ImagenRepository _imagenRepository;
  final CalcularFinanzasProducto _calcularFinanzas;

  StreamSubscription<List<Producto>>? _sub;
  List<Producto> _productos = [];
  bool _cargando = true;
  bool _subiendoImagen = false;
  String? _error;

  ProductosController(
    this._productoRepository,
    this._imagenRepository,
    this._calcularFinanzas,
  ) {
    _escucharProductos();
  }

  List<Producto> get productos => List.unmodifiable(_productos);
  bool get cargando => _cargando;
  bool get subiendoImagen => _subiendoImagen;
  String? get error => _error;

  void _escucharProductos() {
    _cargando = true;
    notifyListeners();

    _sub = _productoRepository.observarProductos().listen(
      (lista) {
        _productos = lista;
        _cargando = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _cargando = false;
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  ResumenFinancieroProducto finanzasDe(
    Producto producto,
    Map<String, Insumo> insumosPorId, {
    double? precioVentaOverride,
  }) {
    return _calcularFinanzas(
      producto: producto,
      insumosPorId: insumosPorId,
      precioVentaOverride: precioVentaOverride,
    );
  }

  Future<String?> subirImagen(File? archivo) async {
    if (archivo == null) return null;
    _subiendoImagen = true;
    _error = null;
    notifyListeners();
    try {
      final url = await _imagenRepository.subirImagenProducto(archivo);
      return url;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _subiendoImagen = false;
      notifyListeners();
    }
  }

  Future<void> guardarProducto(Producto producto) async {
    _error = null;
    notifyListeners();
    try {
      await _productoRepository.guardarProducto(producto);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> eliminarProducto(String id) async {
    _error = null;
    notifyListeners();
    try {
      await _productoRepository.eliminarProducto(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

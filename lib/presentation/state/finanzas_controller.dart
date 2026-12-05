import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/insumo.dart';
import '../../domain/entities/movimiento_capital.dart';
import '../../domain/entities/producto.dart';
import '../../domain/entities/venta.dart';
import '../../domain/repositories/capital_repository.dart';
import '../../domain/repositories/venta_repository.dart';
import '../../domain/usecases/calcular_balance_inversion.dart';
import '../../domain/usecases/registrar_venta.dart';

class FinanzasController extends ChangeNotifier {
  final VentaRepository _ventaRepository;
  final CapitalRepository _capitalRepository;
  final RegistrarVenta _registrarVenta;
  final CalcularBalanceInversion _calcularBalance;

  StreamSubscription<List<Venta>>? _ventasSub;
  StreamSubscription<List<MovimientoCapital>>? _movimientosSub;

  List<Venta> _ventas = [];
  List<MovimientoCapital> _movimientos = [];
  bool _cargando = true;
  String? _error;

  FinanzasController(
    this._ventaRepository,
    this._capitalRepository,
    this._registrarVenta,
    this._calcularBalance,
  ) {
    _escucharDatos();
  }

  List<Venta> get ventas => List.unmodifiable(_ventas);
  List<MovimientoCapital> get movimientos => List.unmodifiable(_movimientos);
  bool get cargando => _cargando;
  String? get error => _error;

  BalanceFinanciero get balance =>
      _calcularBalance(movimientos: _movimientos, ventas: _ventas);

  void _escucharDatos() {
    _cargando = true;
    notifyListeners();

    _ventasSub = _ventaRepository.observarVentas().listen(
      (lista) {
        _ventas = lista;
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

    _movimientosSub = _capitalRepository.observarMovimientos().listen(
      (lista) {
        _movimientos = lista;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  Future<void> venderProducto({
    required String idVenta,
    required Producto producto,
    required Map<String, Insumo> insumosPorId,
    required int cantidad,
    double? precioUnitarioOverride,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _registrarVenta(
        idVenta: idVenta,
        producto: producto,
        insumosPorId: insumosPorId,
        cantidad: cantidad,
        precioUnitarioOverride: precioUnitarioOverride,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> registrarMovimiento(MovimientoCapital movimiento) async {
    _error = null;
    notifyListeners();
    try {
      await _capitalRepository.registrarMovimiento(movimiento);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _ventasSub?.cancel();
    _movimientosSub?.cancel();
    super.dispose();
  }
}

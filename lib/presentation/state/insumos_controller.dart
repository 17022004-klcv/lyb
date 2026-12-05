import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/insumo.dart';
import '../../domain/repositories/insumo_repository.dart';

class InsumosController extends ChangeNotifier {
  final InsumoRepository _repository;
  StreamSubscription<List<Insumo>>? _sub;

  List<Insumo> _insumos = [];
  bool _cargando = true;
  String? _error;

  InsumosController(this._repository) {
    _escucharInsumos();
  }

  List<Insumo> get insumos => List.unmodifiable(_insumos);
  Map<String, Insumo> get insumosPorId => {
    for (final item in _insumos) item.id: item,
  };
  bool get cargando => _cargando;
  String? get error => _error;

  void _escucharInsumos() {
    _cargando = true;
    notifyListeners();

    _sub = _repository.observarInsumos().listen(
      (lista) {
        _insumos = lista;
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

  Future<void> guardarInsumo(Insumo insumo) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.guardarInsumo(insumo);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> eliminarInsumo(String id) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.eliminarInsumo(id);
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

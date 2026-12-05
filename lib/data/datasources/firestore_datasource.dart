import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/insumo_model.dart';
import '../models/movimiento_capital_model.dart';
import '../models/producto_model.dart';
import '../models/venta_model.dart';

class FirestoreDatasource {
  final FirebaseFirestore _db;

  FirestoreDatasource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _insumosRef =>
      _db.collection('insumos');

  CollectionReference<Map<String, dynamic>> get _productosRef =>
      _db.collection('productos');

  CollectionReference<Map<String, dynamic>> get _ventasRef =>
      _db.collection('ventas');

  CollectionReference<Map<String, dynamic>> get _movimientosRef =>
      _db.collection('movimientos_capital');

  // --- Insumos ---
  Stream<List<InsumoModel>> observarInsumos() {
    return _insumosRef.orderBy('nombre').snapshots().map(
          (snap) => snap.docs.map((doc) => InsumoModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> guardarInsumo(InsumoModel model) {
    return _insumosRef.doc(model.id).set(model.toMap(), SetOptions(merge: true));
  }

  Future<void> eliminarInsumo(String id) {
    return _insumosRef.doc(id).delete();
  }

  // --- Productos ---
  Stream<List<ProductoModel>> observarProductos() {
    return _productosRef.orderBy('nombre').snapshots().map(
          (snap) => snap.docs.map((doc) => ProductoModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> guardarProducto(ProductoModel model) {
    return _productosRef.doc(model.id).set(model.toMap(), SetOptions(merge: true));
  }

  Future<void> eliminarProducto(String id) {
    return _productosRef.doc(id).delete();
  }

  // --- Ventas ---
  Stream<List<VentaModel>> observarVentas() {
    return _ventasRef.orderBy('fecha', descending: true).snapshots().map(
          (snap) => snap.docs.map((doc) => VentaModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> registrarVenta(VentaModel model) {
    return _ventasRef.doc(model.id).set(model.toMap());
  }

  // --- Movimientos de Capital ---
  Stream<List<MovimientoCapitalModel>> observarMovimientos() {
    return _movimientosRef.orderBy('fecha', descending: true).snapshots().map(
          (snap) =>
              snap.docs.map((doc) => MovimientoCapitalModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> registrarMovimiento(MovimientoCapitalModel model) {
    return _movimientosRef.doc(model.id).set(model.toMap());
  }
}
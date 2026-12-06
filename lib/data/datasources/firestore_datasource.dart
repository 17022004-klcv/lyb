import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/insumo_model.dart';
import '../models/movimiento_capital_model.dart';
import '../models/producto_model.dart';
import '../models/venta_model.dart';

class FirestoreDatasource {
  final FirebaseFirestore _db;
  final String espacioId;

  FirestoreDatasource({FirebaseFirestore? firestore, this.espacioId = '1'})
    : _db = firestore ?? FirebaseFirestore.instance;

  FirestoreDatasource conEspacio(String nuevoEspacioId) {
    return FirestoreDatasource(firestore: _db, espacioId: nuevoEspacioId);
  }

  CollectionReference<Map<String, dynamic>> get _insumosRef =>
      _db.collection('insumos');

  CollectionReference<Map<String, dynamic>> get _productosRef =>
      _db.collection('productos');

  CollectionReference<Map<String, dynamic>> get _ventasRef =>
      _db.collection('ventas');

  CollectionReference<Map<String, dynamic>> get _movimientosRef =>
      _db.collection('movimientos_capital');

  bool _perteneceAlEspacio(Map<String, dynamic>? data) {
    if (data == null) return false;
    final docEspacio = data['espacioId'];
    if (espacioId == '1') {
      return docEspacio == '1' || docEspacio == null;
    }
    return docEspacio == espacioId;
  }

  Map<String, dynamic> _conEspacioId(Map<String, dynamic> data) {
    return {...data, 'espacioId': espacioId};
  }

  // --- Insumos ---
  Stream<List<InsumoModel>> observarInsumos() {
    return _insumosRef.snapshots().map((snap) {
      final lista = snap.docs
          .where((doc) => _perteneceAlEspacio(doc.data()))
          .map((doc) => InsumoModel.fromFirestore(doc))
          .toList();
      lista.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );
      return lista;
    });
  }

  Future<void> guardarInsumo(InsumoModel model) {
    return _insumosRef
        .doc(model.id)
        .set(_conEspacioId(model.toMap()), SetOptions(merge: true));
  }

  Future<void> eliminarInsumo(String id) {
    return _insumosRef.doc(id).delete();
  }

  // --- Productos ---
  Stream<List<ProductoModel>> observarProductos() {
    return _productosRef.snapshots().map((snap) {
      final lista = snap.docs
          .where((doc) => _perteneceAlEspacio(doc.data()))
          .map((doc) => ProductoModel.fromFirestore(doc))
          .toList();
      lista.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );
      return lista;
    });
  }

  Future<void> guardarProducto(ProductoModel model) {
    return _productosRef
        .doc(model.id)
        .set(_conEspacioId(model.toMap()), SetOptions(merge: true));
  }

  Future<void> eliminarProducto(String id) {
    return _productosRef.doc(id).delete();
  }

  // --- Ventas ---
  Stream<List<VentaModel>> observarVentas() {
    return _ventasRef.snapshots().map((snap) {
      final lista = snap.docs
          .where((doc) => _perteneceAlEspacio(doc.data()))
          .map((doc) => VentaModel.fromFirestore(doc))
          .toList();
      lista.sort((a, b) => b.fecha.compareTo(a.fecha));
      return lista;
    });
  }

  Future<void> registrarVenta(VentaModel model) {
    return _ventasRef.doc(model.id).set(_conEspacioId(model.toMap()));
  }

  // --- Movimientos de Capital ---
  Stream<List<MovimientoCapitalModel>> observarMovimientos() {
    return _movimientosRef.snapshots().map((snap) {
      final lista = snap.docs
          .where((doc) => _perteneceAlEspacio(doc.data()))
          .map((doc) => MovimientoCapitalModel.fromFirestore(doc))
          .toList();
      lista.sort((a, b) => b.fecha.compareTo(a.fecha));
      return lista;
    });
  }

  Future<void> registrarMovimiento(MovimientoCapitalModel model) {
    return _movimientosRef.doc(model.id).set(_conEspacioId(model.toMap()));
  }
}

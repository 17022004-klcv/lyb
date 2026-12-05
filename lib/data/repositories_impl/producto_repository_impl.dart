import '../../domain/entities/producto.dart';
import '../../domain/repositories/producto_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/producto_model.dart';

class ProductoRepositoryImpl implements ProductoRepository {
  final FirestoreDatasource _datasource;

  ProductoRepositoryImpl(this._datasource);

  @override
  Stream<List<Producto>> observarProductos() => _datasource.observarProductos();

  @override
  Future<void> guardarProducto(Producto producto) {
    return _datasource.guardarProducto(ProductoModel.fromEntity(producto));
  }

  @override
  Future<void> eliminarProducto(String id) => _datasource.eliminarProducto(id);
}

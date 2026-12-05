import '../../domain/entities/venta.dart';
import '../../domain/repositories/venta_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/venta_model.dart';

class VentaRepositoryImpl implements VentaRepository {
  final FirestoreDatasource _datasource;

  VentaRepositoryImpl(this._datasource);

  @override
  Stream<List<Venta>> observarVentas() => _datasource.observarVentas();

  @override
  Future<void> registrarVenta(Venta venta) {
    return _datasource.registrarVenta(VentaModel.fromEntity(venta));
  }
}

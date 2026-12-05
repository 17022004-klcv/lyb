import '../../domain/entities/insumo.dart';
import '../../domain/repositories/insumo_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/insumo_model.dart';

class InsumoRepositoryImpl implements InsumoRepository {
  final FirestoreDatasource _datasource;

  InsumoRepositoryImpl(this._datasource);

  @override
  Stream<List<Insumo>> observarInsumos() => _datasource.observarInsumos();

  @override
  Future<void> guardarInsumo(Insumo insumo) {
    return _datasource.guardarInsumo(InsumoModel.fromEntity(insumo));
  }

  @override
  Future<void> eliminarInsumo(String id) => _datasource.eliminarInsumo(id);
}

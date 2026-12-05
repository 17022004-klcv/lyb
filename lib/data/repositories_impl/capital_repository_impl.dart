import '../../domain/entities/movimiento_capital.dart';
import '../../domain/repositories/capital_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/movimiento_capital_model.dart';

class CapitalRepositoryImpl implements CapitalRepository {
  final FirestoreDatasource _datasource;

  CapitalRepositoryImpl(this._datasource);

  @override
  Stream<List<MovimientoCapital>> observarMovimientos() {
    return _datasource.observarMovimientos();
  }

  @override
  Future<void> registrarMovimiento(MovimientoCapital movimiento) {
    return _datasource.registrarMovimiento(
      MovimientoCapitalModel.fromEntity(movimiento),
    );
  }
}

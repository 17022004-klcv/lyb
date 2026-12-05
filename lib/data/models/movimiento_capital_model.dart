import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/movimiento_capital.dart';

class MovimientoCapitalModel extends MovimientoCapital {
  const MovimientoCapitalModel({
    required super.id,
    required super.tipo,
    required super.descripcion,
    required super.monto,
    required super.fecha,
  });

  factory MovimientoCapitalModel.fromEntity(MovimientoCapital entity) {
    return MovimientoCapitalModel(
      id: entity.id,
      tipo: entity.tipo,
      descripcion: entity.descripcion,
      monto: entity.monto,
      fecha: entity.fecha,
    );
  }

  factory MovimientoCapitalModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return MovimientoCapitalModel(
      id: doc.id,
      tipo: data['tipo'] as String? ?? 'inversion',
      descripcion: data['descripcion'] as String? ?? '',
      monto: (data['monto'] as num?)?.toDouble() ?? 0.0,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'descripcion': descripcion,
      'monto': monto,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
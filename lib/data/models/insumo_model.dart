import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/insumo.dart';

class InsumoModel extends Insumo {
  const InsumoModel({
    required super.id,
    required super.nombre,
    required super.unidad,
    required super.precioUnitario,
    required super.actualizadoEn,
  });

  factory InsumoModel.fromEntity(Insumo entity) {
    return InsumoModel(
      id: entity.id,
      nombre: entity.nombre,
      unidad: entity.unidad,
      precioUnitario: entity.precioUnitario,
      actualizadoEn: entity.actualizadoEn,
    );
  }

  factory InsumoModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return InsumoModel(
      id: doc.id,
      nombre: data['nombre'] as String? ?? '',
      unidad: data['unidad'] as String? ?? 'unidad',
      precioUnitario: (data['precioUnitario'] as num?)?.toDouble() ?? 0.0,
      actualizadoEn: (data['actualizadoEn'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'unidad': unidad,
      'precioUnitario': precioUnitario,
      'actualizadoEn': Timestamp.fromDate(actualizadoEn),
    };
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/venta.dart';

class VentaModel extends Venta {
  const VentaModel({
    required super.id,
    required super.productoId,
    required super.nombreProducto,
    required super.cantidad,
    required super.precioUnitarioCobrado,
    required super.costoUnitarioCongelado,
    required super.gananciaTotal,
    required super.margenPorcentaje,
    required super.fecha,
  });

  factory VentaModel.fromEntity(Venta entity) {
    return VentaModel(
      id: entity.id,
      productoId: entity.productoId,
      nombreProducto: entity.nombreProducto,
      cantidad: entity.cantidad,
      precioUnitarioCobrado: entity.precioUnitarioCobrado,
      costoUnitarioCongelado: entity.costoUnitarioCongelado,
      gananciaTotal: entity.gananciaTotal,
      margenPorcentaje: entity.margenPorcentaje,
      fecha: entity.fecha,
    );
  }

  factory VentaModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return VentaModel(
      id: doc.id,
      productoId: data['productoId'] as String? ?? '',
      nombreProducto: data['nombreProducto'] as String? ?? '',
      cantidad: (data['cantidad'] as num?)?.toInt() ?? 1,
      precioUnitarioCobrado: (data['precioUnitarioCobrado'] as num?)?.toDouble() ?? 0.0,
      costoUnitarioCongelado: (data['costoUnitarioCongelado'] as num?)?.toDouble() ?? 0.0,
      gananciaTotal: (data['gananciaTotal'] as num?)?.toDouble() ?? 0.0,
      margenPorcentaje: (data['margenPorcentaje'] as num?)?.toDouble() ?? 0.0,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombreProducto': nombreProducto,
      'cantidad': cantidad,
      'precioUnitarioCobrado': precioUnitarioCobrado,
      'costoUnitarioCongelado': costoUnitarioCongelado,
      'gananciaTotal': gananciaTotal,
      'margenPorcentaje': margenPorcentaje,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
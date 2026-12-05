import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/item_receta.dart';
import '../../domain/entities/producto.dart';

class ProductoModel extends Producto {
  const ProductoModel({
    required super.id,
    required super.nombre,
    required super.categoria,
    super.imagenUrl,
    required super.precioVenta,
    super.costosExtra,
    super.receta,
    super.margenReferencia,
  });

  factory ProductoModel.fromEntity(Producto entity) {
    return ProductoModel(
      id: entity.id,
      nombre: entity.nombre,
      categoria: entity.categoria,
      imagenUrl: entity.imagenUrl,
      precioVenta: entity.precioVenta,
      costosExtra: entity.costosExtra,
      receta: entity.receta,
      margenReferencia: entity.margenReferencia,
    );
  }

  factory ProductoModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final recetaRaw = data['receta'] as List<dynamic>? ?? [];

    final recetaParsed = recetaRaw.map((item) {
      final map = item as Map<String, dynamic>;
      return ItemReceta(
        insumoId: map['insumoId'] as String? ?? '',
        cantidad: (map['cantidad'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();

    return ProductoModel(
      id: doc.id,
      nombre: data['nombre'] as String? ?? '',
      categoria: data['categoria'] as String? ?? 'vela',
      imagenUrl: data['imagenUrl'] as String?,
      precioVenta: (data['precioVenta'] as num?)?.toDouble() ?? 0.0,
      costosExtra: (data['costosExtra'] as num?)?.toDouble() ?? 0.0,
      receta: recetaParsed,
      margenReferencia: (data['margenReferencia'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'categoria': categoria,
      'imagenUrl': imagenUrl,
      'precioVenta': precioVenta,
      'costosExtra': costosExtra,
      'receta': receta
          .map((item) => {
                'insumoId': item.insumoId,
                'cantidad': item.cantidad,
              })
          .toList(),
      'margenReferencia': margenReferencia,
    };
  }
}
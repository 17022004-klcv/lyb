import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lyb/domain/entities/producto.dart';
import 'package:lyb/domain/usecases/calcular_finanzas_producto.dart';
import 'package:lyb/presentation/widgets/producto_card_widget.dart';

void main() {
  testWidgets('ProductoCardWidget muestra el nombre del producto', (
    WidgetTester tester,
  ) async {
    const producto = Producto(
      id: 'p1',
      nombre: 'Vela de lavanda',
      categoria: 'vela',
      precioVenta: 10,
      costosExtra: 1,
    );
    const finanzas = ResumenFinancieroProducto(
      costoMateriales: 2,
      costoUnitarioTotal: 3,
      gananciaUnitaria: 7,
      margenPorcentaje: 70,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProductoCardWidget(producto: producto, finanzas: finanzas),
        ),
      ),
    );

    expect(find.text('Vela de lavanda'), findsOneWidget);
  });
}

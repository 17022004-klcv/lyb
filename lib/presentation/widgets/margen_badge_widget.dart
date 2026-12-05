import 'package:flutter/material.dart';

class MargenBadgeWidget extends StatelessWidget {
  final double gananciaUnitaria;
  final double margenPorcentaje;

  const MargenBadgeWidget({
    super.key,
    required this.gananciaUnitaria,
    required this.margenPorcentaje,
  });

  @override
  Widget build(BuildContext context) {
    final esPositivo = gananciaUnitaria >= 0;
    final colorFondo = esPositivo
        ? Colors.green.withValues(alpha: 0.14)
        : Colors.red.withValues(alpha: 0.14);
    final colorTexto = esPositivo ? Colors.green.shade800 : Colors.red.shade800;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'Ganancia: \$${gananciaUnitaria.toStringAsFixed(2)} (${margenPorcentaje.toStringAsFixed(1)}%)',
        style: TextStyle(
          color: colorTexto,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

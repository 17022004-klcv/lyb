class MovimientoCapital {
  final String id;
  final String tipo; // 'inversion', 'compra_insumo', 'gasto_operativo'
  final String descripcion;
  final double monto;
  final DateTime fecha;

  const MovimientoCapital({
    required this.id,
    required this.tipo,
    required this.descripcion,
    required this.monto,
    required this.fecha,
  });

  bool get esAporte => tipo == 'inversion';
  bool get esCompraInsumo => tipo == 'compra_insumo';
  bool get esGastoOperativo => tipo == 'gasto_operativo';
  bool get esGasto => esCompraInsumo || esGastoOperativo;
}

class UnitConversions {
  static const double _gramosPorKg = 1000.0;
  static const double _gramosPorLb = 453.59237;
  static const double _gramosPorOz = 28.349523125;

  static const double _mlPorLitro = 1000.0;
  static const double _mlPorFlOz = 29.5735295625;

  static String normalizar(String unidad) {
    final limpia = unidad.trim().toLowerCase();
    if (limpia == 'gr' || limpia == 'gramo' || limpia == 'gramos') return 'g';
    if (limpia == 'kilo' || limpia == 'kilos' || limpia == 'kilogramo') {
      return 'kg';
    }
    if (limpia == 'libra' || limpia == 'libras' || limpia == 'lbs') return 'lb';
    if (limpia == 'onza' || limpia == 'onzas' || limpia == 'ozs') return 'oz';
    if (limpia == 'mililitro' || limpia == 'mililitros') return 'ml';
    if (limpia == 'litro' || limpia == 'litros' || limpia == 'lt') return 'l';
    if (limpia == 'fl oz' || limpia == 'floz' || limpia == 'onza fluida') {
      return 'fl_oz';
    }
    if (limpia == 'u' ||
        limpia == 'und' ||
        limpia == 'unidades' ||
        limpia == 'pieza' ||
        limpia == 'piezas') {
      return 'unidad';
    }
    return limpia;
  }

  /// Convierte [valor] desde la unidad [desde] hacia la unidad [hacia].
  /// Retorna `null` si las unidades no pertenecen a la misma magnitud
  /// (por ejemplo, masa vs. volumen o unidad discreta).
  static double? convertir({
    required double valor,
    required String desde,
    required String hacia,
  }) {
    final origen = normalizar(desde);
    final destino = normalizar(hacia);

    if (origen == destino) return valor;

    final gramos = _aGramos(valor, origen);
    final gramosDestino = _aGramos(1.0, destino);
    if (gramos != null && gramosDestino != null) {
      return gramos / gramosDestino;
    }

    final ml = _aMililitros(valor, origen);
    final mlDestino = _aMililitros(1.0, destino);
    if (ml != null && mlDestino != null) {
      return ml / mlDestino;
    }

    return null;
  }

  static double? _aGramos(double valor, String unidad) {
    switch (unidad) {
      case 'g':
        return valor;
      case 'kg':
        return valor * _gramosPorKg;
      case 'lb':
        return valor * _gramosPorLb;
      case 'oz':
        return valor * _gramosPorOz;
      default:
        return null;
    }
  }

  static double? _aMililitros(double valor, String unidad) {
    switch (unidad) {
      case 'ml':
        return valor;
      case 'l':
        return valor * _mlPorLitro;
      case 'fl_oz':
        return valor * _mlPorFlOz;
      default:
        return null;
    }
  }
}

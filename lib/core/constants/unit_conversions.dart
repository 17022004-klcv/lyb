class UnitConversions {
  UnitConversions._();

  // Factores hacia la unidad base indicada
  static const double lbToOz = 16.0;
  static const double lbToG = 453.59237;
  static const double kgToG = 1000.0;
  static const double kgToOz = 35.27396;
  static const double ozToG = 28.34952;
  static const double literToMl = 1000.0;
  static const double gallonToMl = 3785.41178;
  static const double gallonToFlOz = 128.0;

  /// Convierte una cantidad de [valor] desde [unidadOrigen] a [unidadDestino].
  /// Devuelve `null` si las unidades no son compatibles (ej. masa vs volumen).
  static double? convertir({
    required double valor,
    required String unidadOrigen,
    required String unidadDestino,
  }) {
    final origen = unidadOrigen.trim().toLowerCase();
    final destino = unidadDestino.trim().toLowerCase();

    if (origen == destino) return valor;

    // Masa -> gramos como pivote
    double? aGramos(String u, double v) {
      switch (u) {
        case 'g':
          return v;
        case 'kg':
          return v * kgToG;
        case 'lb':
          return v * lbToG;
        case 'oz':
          return v * ozToG;
        default:
          return null;
      }
    }

    double? desdeGramos(String u, double gramos) {
      switch (u) {
        case 'g':
          return gramos;
        case 'kg':
          return gramos / kgToG;
        case 'lb':
          return gramos / lbToG;
        case 'oz':
          return gramos / ozToG;
        default:
          return null;
      }
    }

    final gramos = aGramos(origen, valor);
    if (gramos != null) {
      return desdeGramos(destino, gramos);
    }

    // Volumen -> mililitros como pivote
    double? aMl(String u, double v) {
      switch (u) {
        case 'ml':
          return v;
        case 'l':
          return v * literToMl;
        case 'gal':
          return v * gallonToMl;
        case 'fl oz':
          return v * (gallonToMl / gallonToFlOz);
        default:
          return null;
      }
    }

    double? desdeMl(String u, double ml) {
      switch (u) {
        case 'ml':
          return ml;
        case 'l':
          return ml / literToMl;
        case 'gal':
          return ml / gallonToMl;
        case 'fl oz':
          return ml / (gallonToMl / gallonToFlOz);
        default:
          return null;
      }
    }

    final ml = aMl(origen, valor);
    if (ml != null) {
      return desdeMl(destino, ml);
    }

    return null;
  }

  /// Calcula el precio por unidad base a partir del precio pagado en [unidadCompra].
  /// Ejemplo: compraste 1 'lb' a $3.00 y quieres el precio por 'oz' -> $3.00 / 16 = $0.1875.
  static double? precioPorUnidadBase({
    required double precioTotalCompra,
    required double cantidadComprada,
    required String unidadCompra,
    required String unidadBase,
  }) {
    if (cantidadComprada <= 0) return null;
    final cantidadEnUnidadBase = convertir(
      valor: cantidadComprada,
      unidadOrigen: unidadCompra,
      unidadDestino: unidadBase,
    );
    if (cantidadEnUnidadBase == null || cantidadEnUnidadBase <= 0) return null;
    return precioTotalCompra / cantidadEnUnidadBase;
  }
}

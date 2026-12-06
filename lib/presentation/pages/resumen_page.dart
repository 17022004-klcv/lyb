import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/producto.dart';
import '../state/auth_controller.dart';
import '../state/finanzas_controller.dart';
import '../state/productos_controller.dart';

class ResumenPage extends StatefulWidget {
  const ResumenPage({super.key});

  @override
  State<ResumenPage> createState() => _ResumenPageState();
}

class _ResumenPageState extends State<ResumenPage> {
  static const List<String> _nombresMeses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  int? _mesSeleccionado; // null = todo el año
  int _anioSeleccionado = DateTime.now().year;

  bool _perteneceAlPeriodo(DateTime fecha) {
    if (fecha.year != _anioSeleccionado) return false;
    if (_mesSeleccionado != null && fecha.month != _mesSeleccionado) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final finanzasCtrl = context.watch<FinanzasController>();
    final productosCtrl = context.watch<ProductosController>();
    final authCtrl = context.watch<AuthController>();

    final ventasFiltradas = finanzasCtrl.ventas
        .where((v) => _perteneceAlPeriodo(v.fecha))
        .toList();
    final movimientosFiltrados = finanzasCtrl.movimientos
        .where((m) => _perteneceAlPeriodo(m.fecha))
        .toList();

    final double inversionPeriodo = movimientosFiltrados.fold<double>(
      0.0,
      (acc, m) => m.esAporte ? acc + m.monto : acc,
    );
    final double ingresosPeriodo = ventasFiltradas.fold<double>(
      0.0,
      (acc, v) => acc + v.totalVenta,
    );
    final double gananciaPeriodo = ventasFiltradas.fold<double>(
      0.0,
      (acc, v) => acc + v.gananciaTotal,
    );
    final double costoVentasPeriodo = ingresosPeriodo - gananciaPeriodo;

    final gastosPeriodo = movimientosFiltrados.where((m) => m.esGasto).toList();
    final double totalGastosPeriodo = gastosPeriodo.fold<double>(
      0.0,
      (acc, m) => acc + m.monto,
    );
    final double gastosMaterialesPeriodo = gastosPeriodo
        .where((m) => m.esCompraInsumo)
        .fold<double>(0.0, (acc, m) => acc + m.monto);
    final double gastosOperativosPeriodo = gastosPeriodo
        .where((m) => m.esGastoOperativo)
        .fold<double>(0.0, (acc, m) => acc + m.monto);
    final double balanceNetoPeriodo = gananciaPeriodo - totalGastosPeriodo;

    // Categoría principal: velas vs jabones
    final Map<String, Producto> productosPorId = {
      for (final p in productosCtrl.productos) p.id: p,
    };

    double totalVelas = 0;
    double totalJabones = 0;
    final Map<String, int> conteoVelas = {};
    final Map<String, int> conteoJabones = {};

    for (final v in ventasFiltradas) {
      final prod = productosPorId[v.productoId];
      final cat = (prod?.categoria ?? '').toLowerCase();
      final esJabon = cat.contains('jab');

      if (esJabon) {
        totalJabones += v.totalVenta;
        conteoJabones[v.nombreProducto] =
            (conteoJabones[v.nombreProducto] ?? 0) + v.cantidad;
      } else {
        totalVelas += v.totalVenta;
        conteoVelas[v.nombreProducto] =
            (conteoVelas[v.nombreProducto] ?? 0) + v.cantidad;
      }
    }

    final aniosDisponibles = <int>{
      DateTime.now().year,
      ...finanzasCtrl.ventas.map((v) => v.fecha.year),
      ...finanzasCtrl.movimientos.map((m) => m.fecha.year),
    }.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthController>().cerrarSesion(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (authCtrl.usuario?.email != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Sesión: ${authCtrl.usuario!.email}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ),

          // Filtros de Mes y Año
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _mesSeleccionado,
                  decoration: const InputDecoration(
                    labelText: 'Mes',
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Todo el año'),
                    ),
                    ...List.generate(
                      12,
                      (i) => DropdownMenuItem<int?>(
                        value: i + 1,
                        child: Text(_nombresMeses[i]),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _mesSeleccionado = val),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<int>(
                  initialValue: _anioSeleccionado,
                  decoration: const InputDecoration(
                    labelText: 'Año',
                    isDense: true,
                  ),
                  items: aniosDisponibles
                      .map(
                        (a) =>
                            DropdownMenuItem<int>(value: a, child: Text('$a')),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _anioSeleccionado = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Métricas clave del período
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _MetricaCard(
                titulo: 'Inversión',
                valor: '\$${inversionPeriodo.toStringAsFixed(2)}',
              ),
              _MetricaCard(
                titulo: 'Ventas',
                valor: '\$${ingresosPeriodo.toStringAsFixed(2)}',
              ),
              _MetricaCard(
                titulo: 'Ganancia bruta',
                valor: '\$${gananciaPeriodo.toStringAsFixed(2)}',
              ),
              _MetricaCard(
                titulo: 'Gastos',
                valor: '\$${totalGastosPeriodo.toStringAsFixed(2)}',
              ),
              _MetricaCard(
                titulo: 'Balance neto',
                valor: '\$${balanceNetoPeriodo.toStringAsFixed(2)}',
              ),
              _MetricaCard(
                titulo: 'Costo de ventas',
                valor: '\$${costoVentasPeriodo.toStringAsFixed(2)}',
              ),
            ],
          ),
          const SizedBox(height: 14),

          _GastosPeriodoCard(
            total: totalGastosPeriodo,
            totalMateriales: gastosMaterialesPeriodo,
            totalOperativos: gastosOperativosPeriodo,
            cantidad: gastosPeriodo.length,
          ),
          const SizedBox(height: 14),

          // Gráfica Velas vs Jabones
          _GraficaCategoriasCard(
            totalVelas: totalVelas,
            totalJabones: totalJabones,
          ),
          const SizedBox(height: 14),

          // Más vendidos por tipo: Velas y Jabones
          _RankingMasVendidosCard(
            titulo: 'Velas más vendidas',
            conteos: conteoVelas,
          ),
          const SizedBox(height: 14),
          _RankingMasVendidosCard(
            titulo: 'Jabones más vendidos',
            conteos: conteoJabones,
          ),
        ],
      ),
    );
  }
}

class _MetricaCard extends StatelessWidget {
  final String titulo;
  final String valor;

  const _MetricaCard({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              titulo,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 4),
            Text(
              valor,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _GastosPeriodoCard extends StatelessWidget {
  final double total;
  final double totalMateriales;
  final double totalOperativos;
  final int cantidad;

  const _GastosPeriodoCard({
    required this.total,
    required this.totalMateriales,
    required this.totalOperativos,
    required this.cantidad,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final base = total > 0 ? total : 1.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 20,
                  color: colorScheme.secondary,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Gastos del período',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Spacer(),
                Text(
                  '$cantidad registro${cantidad == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _BarraProgresoItem(
              etiqueta: 'Materiales / insumos',
              montoTexto: '\$${totalMateriales.toStringAsFixed(2)}',
              fraccion: (totalMateriales / base).clamp(0.0, 1.0),
              color: colorScheme.secondary,
            ),
            const SizedBox(height: 10),
            _BarraProgresoItem(
              etiqueta: 'Gastos operativos',
              montoTexto: '\$${totalOperativos.toStringAsFixed(2)}',
              fraccion: (totalOperativos / base).clamp(0.0, 1.0),
              color: colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _GraficaCategoriasCard extends StatelessWidget {
  final double totalVelas;
  final double totalJabones;

  const _GraficaCategoriasCard({
    required this.totalVelas,
    required this.totalJabones,
  });

  @override
  Widget build(BuildContext context) {
    final mayor = totalVelas > totalJabones ? totalVelas : totalJabones;
    final fracVelas = mayor > 0 ? (totalVelas / mayor).clamp(0.0, 1.0) : 0.0;
    final fracJabones = mayor > 0
        ? (totalJabones / mayor).clamp(0.0, 1.0)
        : 0.0;
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Velas vs. Jabones (ventas \$)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            _BarraProgresoItem(
              etiqueta: 'Velas',
              montoTexto: '\$${totalVelas.toStringAsFixed(2)}',
              fraccion: fracVelas,
              color: primary,
            ),
            const SizedBox(height: 10),
            _BarraProgresoItem(
              etiqueta: 'Jabones',
              montoTexto: '\$${totalJabones.toStringAsFixed(2)}',
              fraccion: fracJabones,
              color: primary.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingMasVendidosCard extends StatelessWidget {
  final String titulo;
  final Map<String, int> conteos;

  const _RankingMasVendidosCard({required this.titulo, required this.conteos});

  @override
  Widget build(BuildContext context) {
    final ordenados = conteos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = ordenados.take(5).toList();
    final maxUnidades = top.isNotEmpty ? top.first.value : 1;
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            if (top.isEmpty)
              const Text(
                'Sin ventas en este período.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            else
              ...top.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _BarraProgresoItem(
                    etiqueta: entry.key,
                    montoTexto: '${entry.value} u.',
                    fraccion: (entry.value / maxUnidades).clamp(0.0, 1.0),
                    color: primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarraProgresoItem extends StatelessWidget {
  final String etiqueta;
  final String montoTexto;
  final double fraccion;
  final Color color;

  const _BarraProgresoItem({
    required this.etiqueta,
    required this.montoTexto,
    required this.fraccion,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(etiqueta, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Text(
              montoTexto,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraccion,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

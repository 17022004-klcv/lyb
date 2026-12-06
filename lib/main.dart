import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/auth_datasource.dart';
import 'data/datasources/cloudinary_datasource.dart';
import 'data/datasources/firestore_datasource.dart';
import 'data/repositories_impl/capital_repository_impl.dart';
import 'data/repositories_impl/imagen_repository_impl.dart';
import 'data/repositories_impl/insumo_repository_impl.dart';
import 'data/repositories_impl/producto_repository_impl.dart';
import 'data/repositories_impl/venta_repository_impl.dart';
import 'domain/usecases/calcular_balance_inversion.dart';
import 'domain/usecases/calcular_finanzas_producto.dart';
import 'domain/usecases/registrar_venta.dart';
import 'presentation/pages/gastos_page.dart';
import 'presentation/pages/insumos_page.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/productos_page.dart';
import 'presentation/pages/resumen_page.dart';
import 'presentation/pages/ventas_page.dart';
import 'presentation/state/auth_controller.dart';
import 'presentation/state/finanzas_controller.dart';
import 'presentation/state/insumos_controller.dart';
import 'presentation/state/productos_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp();

  final authDs = AuthDatasource();
  final baseFirestoreDs = FirestoreDatasource();
  final cloudinaryDs = CloudinaryDatasource(
    cloudName: dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '',
    uploadPreset: dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '',
  );

  final imagenRepo = ImagenRepositoryImpl(cloudinaryDs);
  final calcularFinanzas = CalcularFinanzasProducto();
  final calcularBalance = CalcularBalanceInversion();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController(authDs)),
        ProxyProvider<AuthController, FirestoreDatasource>(
          update: (_, auth, _) => baseFirestoreDs.conEspacio(auth.espacioId),
        ),
        ChangeNotifierProxyProvider<FirestoreDatasource, InsumosController>(
          create: (_) =>
              InsumosController(InsumoRepositoryImpl(baseFirestoreDs)),
          update: (_, ds, _) => InsumosController(InsumoRepositoryImpl(ds)),
        ),
        ChangeNotifierProxyProvider<FirestoreDatasource, ProductosController>(
          create: (_) => ProductosController(
            ProductoRepositoryImpl(baseFirestoreDs),
            imagenRepo,
            calcularFinanzas,
          ),
          update: (_, ds, _) => ProductosController(
            ProductoRepositoryImpl(ds),
            imagenRepo,
            calcularFinanzas,
          ),
        ),
        ChangeNotifierProxyProvider<FirestoreDatasource, FinanzasController>(
          create: (_) {
            final ventaRepo = VentaRepositoryImpl(baseFirestoreDs);
            final capitalRepo = CapitalRepositoryImpl(baseFirestoreDs);
            final registrarVenta = RegistrarVenta(ventaRepo, calcularFinanzas);
            return FinanzasController(
              ventaRepo,
              capitalRepo,
              registrarVenta,
              calcularBalance,
            );
          },
          update: (_, ds, _) {
            final ventaRepo = VentaRepositoryImpl(ds);
            final capitalRepo = CapitalRepositoryImpl(ds);
            final registrarVenta = RegistrarVenta(ventaRepo, calcularFinanzas);
            return FinanzasController(
              ventaRepo,
              capitalRepo,
              registrarVenta,
              calcularBalance,
            );
          },
        ),
      ],
      child: const VelasJabonesApp(),
    ),
  );
}

class VelasJabonesApp extends StatelessWidget {
  const VelasJabonesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuentas Velas y Jabones',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.watch<AuthController>();

    if (authCtrl.cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!authCtrl.estaAutenticado) {
      return const LoginPage();
    }

    return const _HomeNavegacion();
  }
}

class _HomeNavegacion extends StatefulWidget {
  const _HomeNavegacion();

  @override
  State<_HomeNavegacion> createState() => _HomeNavegacionState();
}

class _HomeNavegacionState extends State<_HomeNavegacion> {
  int _indiceActual = 0;

  final List<Widget> _paginas = const [
    ResumenPage(),
    ProductosPage(),
    VentasPage(),
    GastosPage(),
    InsumosPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _paginas[_indiceActual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (idx) => setState(() => _indiceActual = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_fire_department_outlined),
            selectedIcon: Icon(Icons.local_fire_department),
            label: 'Productos',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Ventas',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Gastos',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Insumos',
          ),
        ],
      ),
    );
  }
}

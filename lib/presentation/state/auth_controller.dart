import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../data/datasources/auth_datasource.dart';

class AuthController extends ChangeNotifier {
  final AuthDatasource _authDatasource;
  late final StreamSubscription<User?> _subscripcion;

  User? _usuario;
  bool _cargando = true;
  bool _procesandoLogin = false;
  String? _error;

  /// Correos autorizados para compartir el espacio principal del taller.
  /// Cualquier otro correo usará su propio UID como espacio aislado.
  static const Set<String> _correosTallerCompartido = {
    // Agrega aquí tu correo y el del 2.º teléfono en minúsculas:
    // 'tu_correo@gmail.com',
    // 'segundo_telefono@gmail.com',
  };

  AuthController(this._authDatasource) {
    _usuario = _authDatasource.usuarioActual;
    _cargando = false;
    _subscripcion = _authDatasource.estadoUsuario.listen((user) {
      _usuario = user;
      _cargando = false;
      notifyListeners();
    });
  }

  User? get usuario => _usuario;
  bool get estaAutenticado => _usuario != null;
  bool get cargando => _cargando;
  bool get procesandoLogin => _procesandoLogin;
  String? get error => _error;

  /// Devuelve 'taller_principal' para las cuentas compartidas,
  /// o el UID individual para aislar los datos de un tercer teléfono.
  String get espacioId {
    final email = _usuario?.email?.trim().toLowerCase();
    if (email != null && _correosTallerCompartido.contains(email)) {
      return 'taller_principal';
    }
    return _usuario?.uid ?? 'sin_sesion';
  }

  Future<void> iniciarConGoogle() async {
    if (_procesandoLogin) return;
    _procesandoLogin = true;
    _error = null;
    notifyListeners();

    try {
      await _authDatasource.iniciarSesionConGoogle();
    } catch (e) {
      _error = 'No se pudo iniciar sesión con Google: $e';
    } finally {
      _procesandoLogin = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    await _authDatasource.cerrarSesion();
  }

  @override
  void dispose() {
    _subscripcion.cancel();
    super.dispose();
  }
}

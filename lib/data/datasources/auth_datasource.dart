import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthDatasource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _inicializacionGoogle;

  AuthDatasource({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Stream<User?> get estadoUsuario => _firebaseAuth.authStateChanges();

  User? get usuarioActual => _firebaseAuth.currentUser;

  Future<void> _asegurarGoogleInicializado() {
    return _inicializacionGoogle ??= _googleSignIn.initialize();
  }

  Future<UserCredential?> iniciarSesionConGoogle() async {
    await _asegurarGoogleInicializado();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'El inicio de sesión con Google no está disponible en esta plataforma.',
      );
    }

    final GoogleSignInAccount cuentaGoogle;
    try {
      cuentaGoogle = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final idToken = cuentaGoogle.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'Google no devolvió un idToken.',
      );
    }

    final credencial = GoogleAuthProvider.credential(idToken: idToken);
    return _firebaseAuth.signInWithCredential(credencial);
  }

  Future<void> cerrarSesion() async {
    await _asegurarGoogleInicializado();
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}

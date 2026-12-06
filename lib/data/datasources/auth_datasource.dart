import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthDatasource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthDatasource({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<User?> get estadoUsuario => _firebaseAuth.authStateChanges();

  User? get usuarioActual => _firebaseAuth.currentUser;

  Future<UserCredential?> iniciarSesionConGoogle() async {
    final cuentaGoogle = await _googleSignIn.signIn();
    if (cuentaGoogle == null) return null; // El usuario canceló el selector

    final authGoogle = await cuentaGoogle.authentication;
    final credencial = GoogleAuthProvider.credential(
      accessToken: authGoogle.accessToken,
      idToken: authGoogle.idToken,
    );

    return _firebaseAuth.signInWithCredential(credencial);
  }

  Future<void> cerrarSesion() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}

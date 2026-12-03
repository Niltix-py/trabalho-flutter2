import 'package:firebase_auth/firebase_auth.dart';

import '../../core/failure.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> watchUser() => _auth.authStateChanges().map(
    (u) => u == null ? null : AppUser(uid: u.uid, email: u.email ?? ''),
  );

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> register(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'network-request-failed' => const Failure(
          FailureKind.network,
          'Sem conexão. Tente novamente.',
        ),
        'email-already-in-use' => const Failure(
          FailureKind.auth,
          'Este e-mail já está cadastrado.',
        ),
        'weak-password' => const Failure(
          FailureKind.auth,
          'Use uma senha com pelo menos 6 caracteres.',
        ),
        'invalid-email' => const Failure(FailureKind.auth, 'E-mail inválido.'),
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          const Failure(FailureKind.auth, 'E-mail ou senha incorretos.'),
        _ => const Failure(
          FailureKind.unknown,
          'Não foi possível concluir. Tente novamente.',
        ),
      };
    }
  }
}

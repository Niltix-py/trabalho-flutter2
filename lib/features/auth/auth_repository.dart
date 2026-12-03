/// Sessão autenticada exposta ao restante do app sem tipos do Firebase.
class AppUser {
  const AppUser({required this.uid, required this.email});
  final String uid;
  final String email;
}

abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
}

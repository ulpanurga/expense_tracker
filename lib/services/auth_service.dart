import 'package:firebase_auth/firebase_auth.dart';

/// Вся работа с Firebase Authentication в одном классе.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Поток (Stream): сообщает, вошёл пользователь или вышел.
  Stream<User?> get userChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
  }

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() => _auth.signOut();

  /// Понятное сообщение об ошибке на русском.
  static String errorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Этот email уже зарегистрирован';
        case 'invalid-email':
          return 'Некорректный email';
        case 'weak-password':
          return 'Слишком простой пароль (минимум 6 символов)';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Неверный email или пароль';
        case 'network-request-failed':
          return 'Нет подключения к интернету';
      }
      return e.message ?? 'Ошибка авторизации';
    }
    return 'Неизвестная ошибка: $e';
  }
}

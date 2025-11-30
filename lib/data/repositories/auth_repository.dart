import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  // Instância do Firebase Auth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Verifica se já tem usuário logado quando o app abre
  User? get currentUser => _auth.currentUser;

  // Stream para ouvir se o usuário logou ou deslogou em tempo real
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Função de Login
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Função de Cadastro (Cria conta no Firebase)
  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Função de Logout (Sair)
  Future<void> logout() async {
    await _auth.signOut();
  }
}
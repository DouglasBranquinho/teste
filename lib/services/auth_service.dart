// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para monitorar o estado de autenticação
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Obter o usuário atual
  User? get currentUser => _auth.currentUser;

  // Função para Login
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // Função para Cadastro com Nome
  Future<void> createUserWithEmailAndPassword(
      String name, String email, String password) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Atualiza o perfil do usuário com o nome
      await userCredential.user?.updateDisplayName(name);
      await userCredential.user?.reload();
    } catch (e) {
      rethrow;
    }
  }

  // Função para Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool isLoading = false;
  String? errorMessage;

  // Função para fazer Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authRepository.login(email, password);
      _setLoading(false);
      return true; // Sucesso
    } catch (e) {
      errorMessage = e.toString();
      _setLoading(false);
      return false; // Falha
    }
  }

  // Função para Registrar (Criar conta)
  Future<bool> register(String email, String password) async {
    _setLoading(true);
    try {
      await _authRepository.register(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners(); // Avisa a tela para atualizar (ex: mostrar rodinha de carregar)
  }
}
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

class AddTransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepository();

  bool isLoading = false;
  String? errorMessage;

  // Função para salvar a transação
  Future<bool> addTransaction({
    required String title,
    required double value,
    required String category,
    required String type, // 'receita' ou 'despesa'
    required DateTime date,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw Exception("Usuário não logado");

      final newTransaction = TransactionModel(
        id: '', // O repository vai gerar ou ignorar isso na criação
        title: title,
        value: value,
        date: date,
        category: category,
        type: type,
        userId: userId,
      );

      await _repository.addTransaction(newTransaction);

      isLoading = false;
      notifyListeners();
      return true; // Sucesso
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
      return false; // Erro
    }
  }
}
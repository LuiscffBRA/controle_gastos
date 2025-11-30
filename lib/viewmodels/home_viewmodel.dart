import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ADICIONE ISSO (se der erro, rode: flutter pub add shared_preferences)
import '../data/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

class HomeViewModel extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get userId => _auth.currentUser?.uid ?? '';

  // --- NOVO: Variável da Meta ---
  double budgetLimit = 2000.00; // Valor padrão inicial

  HomeViewModel() {
    _loadBudget(); // Carrega a meta salva ao iniciar
  }

  Stream<List<TransactionModel>> get transactionsStream =>
      _repository.getTransactions(userId);

  // ... (Mantenha calculateBalance, calculateIncome, calculateExpense iguais) ...
  double calculateBalance(List<TransactionModel> transactions) {
    // ... (seu código anterior)
    double total = 0;
    for (var item in transactions) {
      if (item.type == 'receita') {
        total += item.value;
      } else {
        total -= item.value;
      }
    }
    return total;
  }

  double calculateIncome(List<TransactionModel> transactions) {
    // ... (seu código anterior)
    return transactions
        .where((item) => item.type == 'receita')
        .fold(0.0, (sum, item) => sum + item.value);
  }

  double calculateExpense(List<TransactionModel> transactions) {
    // ... (seu código anterior)
    return transactions
        .where((item) => item.type == 'despesa')
        .fold(0.0, (sum, item) => sum + item.value);
  }

  // --- NOVA LÓGICA DE META (BUDGET) ---

  // Carrega a meta da memória do celular
  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    budgetLimit = prefs.getDouble('user_budget') ?? 2000.00;
    notifyListeners();
  }

  // Salva uma nova meta
  Future<void> setBudgetLimit(double newLimit) async {
    budgetLimit = newLimit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_budget', newLimit);
    notifyListeners();
  }

  // Calcula a porcentagem gasta (0.0 a 1.0)
  double calculateBudgetProgress(double totalDespesas) {
    if (budgetLimit <= 0) return 0.0;
    double progress = totalDespesas / budgetLimit;
    return progress > 1.0 ? 1.0 : progress; // Trava em 100%
  }

  // Define a cor da barra (Verde -> Amarelo -> Vermelho)
  Color getBudgetColor(double totalDespesas) {
    double progress = totalDespesas / budgetLimit;
    if (progress < 0.7) return Colors.green; // Tranquilo
    if (progress < 1.0) return Colors.amber; // Alerta (Próximo do limite)
    return Colors.red; // Estourou!
  }
  // ------------------------------------

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
  }
}
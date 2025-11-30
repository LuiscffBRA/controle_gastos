import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/transaction_model.dart';

class TransactionRepository {
  // Pega a referência da coleção 'transactions' no Firestore
  final CollectionReference _collection =
  FirebaseFirestore.instance.collection('transactions');

  // 1. ADICIONAR TRANSAÇÃO
  Future<void> addTransaction(TransactionModel transaction) async {
    // Cria um documento vazio para gerar o ID automaticamente
    DocumentReference docRef = _collection.doc();

    // Atualiza o ID do modelo para ser igual ao do documento
    transaction.id = docRef.id;

    // Salva os dados no Firestore usando o mapa do modelo
    await docRef.set(transaction.toMap());
  }

  // 2. OBTER TRANSAÇÕES (SOLUÇÃO DEFINITIVA)
  // Filtra pelo usuário logado E ordena por data (mais recente primeiro)
  Stream<List<TransactionModel>> getTransactions(String userId) {
    return _collection
        .where('userId', isEqualTo: userId) // Filtro
        .orderBy('date', descending: true)  // Ordenação (Requer Índice)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TransactionModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // 3. EXCLUIR TRANSAÇÃO
  Future<void> deleteTransaction(String transactionId) async {
    await _collection.doc(transactionId).delete();
  }
}
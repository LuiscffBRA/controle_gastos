import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  String id;
  String title;
  double value;
  DateTime date;
  String category;
  String type; // 'receita' ou 'despesa'
  String userId; // Para saber de qual usuário é essa transação

  TransactionModel({
    required this.id,
    required this.title,
    required this.value,
    required this.date,
    required this.category,
    required this.type,
    required this.userId,
  });

  // Converte um Documento do Firebase para um Objeto TransactionModel
  // Usado quando lemos os dados do banco
  factory TransactionModel.fromMap(Map<String, dynamic> map, String docId) {
    return TransactionModel(
      id: docId,
      title: map['title'] ?? '',
      value: (map['value'] ?? 0.0).toDouble(),
      // O Firebase salva Data como Timestamp, precisamos converter
      date: (map['date'] as Timestamp).toDate(),
      category: map['category'] ?? 'Outros',
      type: map['type'] ?? 'despesa',
      userId: map['userId'] ?? '',
    );
  }

  // Converte nosso Objeto para um Mapa (JSON)
  // Usado quando vamos salvar/enviar para o banco
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'value': value,
      'date': Timestamp.fromDate(date), // Converte Data para Timestamp do Firebase
      'category': category,
      'type': type,
      'userId': userId,
    };
  }
}
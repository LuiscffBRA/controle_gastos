import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/home_viewmodel.dart';
import '../models/transaction_model.dart';
import 'login_view.dart';
import 'add_transaction_view.dart';
import 'widgets/balance_chart.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  // --- PALETA DE CORES DA IMAGEM ---
  static const Color bgColor = Color(0xFF0D1216);      // Fundo quase preto
  static const Color cardColor = Color(0xFF181F26);    // Cinza azulado (inputs)
  static const Color accentBlue = Color(0xFF1E88E5);   // Azul vibrante
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB0BEC5);
  // Cores semânticas ajustadas para fundo escuro (mais neon)
  static const Color successGreen = Color(0xFF00E676);
  static const Color errorRed = Color(0xFFFF5252);

  // Função para abrir diálogo de editar meta
  void _showEditBudgetDialog(BuildContext context, HomeViewModel viewModel) {
    final controller = TextEditingController(text: viewModel.budgetLimit.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor, // Fundo escuro
        title: const Text("Definir Meta Mensal", style: TextStyle(color: textWhite)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: textWhite),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            prefixText: "R\$ ",
            prefixStyle: const TextStyle(color: accentBlue),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: textGrey)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: accentBlue)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancelar", style: TextStyle(color: textGrey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: accentBlue),
            onPressed: () {
              final val = double.tryParse(controller.text.replaceAll(',', '.'));
              if (val != null) {
                viewModel.setBudgetLimit(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text("Salvar", style: TextStyle(color: textWhite)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: bgColor, // Fundo escuro principal
          appBar: AppBar(
            backgroundColor: bgColor, // AppBar mesclada com fundo
            elevation: 0,
            title: const Text('Meus Gastos', style: TextStyle(color: textWhite)),
            iconTheme: const IconThemeData(color: textWhite),
            actions: [
              IconButton(
                icon: const Icon(Icons.track_changes),
                tooltip: "Definir Meta",
                onPressed: () => _showEditBudgetDialog(context, viewModel),
              ),
              IconButton(
                icon: const Icon(Icons.exit_to_app),
                onPressed: () {
                  viewModel.logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginView()),
                        (route) => false,
                  );
                },
              )
            ],
          ),
          body: StreamBuilder<List<TransactionModel>>(
            stream: viewModel.transactionsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: accentBlue));
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Nenhuma transação cadastrada.", style: TextStyle(color: textGrey)));
              }

              final transactions = snapshot.data!;
              final saldo = viewModel.calculateBalance(transactions);
              final receitas = viewModel.calculateIncome(transactions);
              final despesas = viewModel.calculateExpense(transactions);

              // Cálculos da Meta
              final progress = viewModel.calculateBudgetProgress(despesas);
              final progressColor = viewModel.getBudgetColor(despesas);

              return Column(
                children: [
                  // 1. CARD DE SALDO (Estilo Input Field da Imagem)
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    color: cardColor, // Cor do "Input" da imagem
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                            color: saldo >= 0 ? successGreen.withOpacity(0.3) : errorRed.withOpacity(0.3),
                            width: 1
                        )
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column( // Mudei para Column para dar mais destaque
                        children: [
                          const Text('Saldo Atual',
                              style: TextStyle(color: textGrey, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text(
                            NumberFormat.simpleCurrency(locale: 'pt_BR').format(saldo),
                            style: TextStyle(
                                color: saldo >= 0 ? successGreen : errorRed, // Cor no texto
                                fontSize: 32,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. BARRA DE META
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Meta: ${NumberFormat.simpleCurrency(locale: 'pt_BR').format(viewModel.budgetLimit)}",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: textGrey)),
                            Text("${(progress * 100).toStringAsFixed(0)}%",
                                style: TextStyle(fontWeight: FontWeight.bold, color: progressColor)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: cardColor, // Fundo da barra mais escuro
                          color: progressColor,
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        if (progress >= 1.0)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text("⚠️ Limite atingido!", style: TextStyle(color: errorRed, fontSize: 12)),
                          ),
                      ],
                    ),
                  ),

                  const Divider(color: cardColor, thickness: 1),

                  // 3. GRÁFICO
                  SizedBox(
                      height: 180,
                      child: BalanceChart(receitas: receitas, despesas: despesas)
                  ),

                  const Divider(color: cardColor, thickness: 1),

                  // 4. LISTA
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Últimas Transações",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textWhite),
                      ),
                    ),
                  ),

                  Expanded(
                    child: ListView.builder(
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final item = transactions[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                              color: cardColor, // Fundo de cada item
                              borderRadius: BorderRadius.circular(8)
                          ),
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              backgroundColor: item.type == 'receita'
                                  ? successGreen.withOpacity(0.1)
                                  : errorRed.withOpacity(0.1),
                              child: Icon(
                                item.type == 'receita'
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                color: item.type == 'receita' ? successGreen : errorRed,
                                size: 20,
                              ),
                            ),
                            title: Text(item.title, style: const TextStyle(color: textWhite, fontWeight: FontWeight.w500)),
                            subtitle: Text(
                              "${item.category} • ${DateFormat('dd/MM').format(item.date)}",
                              style: const TextStyle(color: textGrey),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  NumberFormat.simpleCurrency(locale: 'pt_BR').format(item.value),
                                  style: TextStyle(
                                    color: item.type == 'receita' ? successGreen : errorRed,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: textGrey, size: 20),
                                  onPressed: () => viewModel.deleteTransaction(item.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: accentBlue, // Azul vibrante da imagem
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddTransactionView()),
              );
            },
            child: const Icon(Icons.add, color: textWhite),
          ),
        );
      },
    );
  }
}
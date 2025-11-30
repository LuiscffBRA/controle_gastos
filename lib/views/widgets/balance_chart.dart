// lib/views/widgets/balance_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BalanceChart extends StatelessWidget {
  final double receitas;
  final double despesas;

  const BalanceChart({
    super.key,
    required this.receitas,
    required this.despesas,
  });

  @override
  Widget build(BuildContext context) {
    if (receitas == 0 && despesas == 0) {
      return const SizedBox(
        height: 150,
        child: Center(child: Text("Adicione transações para ver o gráfico")),
      );
    }

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              color: Colors.green,
              value: receitas,
              title: '${((receitas / (receitas + despesas)) * 100).toStringAsFixed(0)}%',
              radius: 50,
              titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            PieChartSectionData(
              color: Colors.red,
              value: despesas,
              title: '${((despesas / (receitas + despesas)) * 100).toStringAsFixed(0)}%',
              radius: 50,
              titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
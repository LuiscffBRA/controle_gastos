import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/add_transaction_viewmodel.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final _titleController = TextEditingController();
  final _valueController = TextEditingController();

  String _selectedType = 'despesa'; // Padrão
  String _selectedCategory = 'Alimentação'; // Padrão
  DateTime _selectedDate = DateTime.now();

  // --- PALETA DE CORES ---
  static const Color bgColor = Color(0xFF0D1216);      // Fundo Preto/Azulado
  static const Color inputColor = Color(0xFF181F26);   // Fundo dos Inputs
  static const Color accentBlue = Color(0xFF1E88E5);   // Azul Vibrante
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB0BEC5);

  final List<String> _categories = [
    'Alimentação', 'Transporte', 'Lazer', 'Moradia', 'Salário', 'Outros'
  ];

  // Estilo padrão para os inputs escuros
  InputDecoration _darkInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textGrey),
      filled: true,
      fillColor: inputColor, // Cor de fundo do campo
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // Sem borda preta padrão
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: accentBlue), // Borda azul ao focar
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor, // Fundo Escuro
      appBar: AppBar(
        title: const Text("Nova Transação", style: TextStyle(color: textWhite)),
        backgroundColor: accentBlue, // Topo Azul
        iconTheme: const IconThemeData(color: textWhite),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 1. Título
              TextField(
                controller: _titleController,
                style: const TextStyle(color: textWhite), // Texto digitado branco
                decoration: _darkInputDecoration('Título (Ex: Almoço)'),
              ),
              const SizedBox(height: 16),

              // 2. Valor
              TextField(
                controller: _valueController,
                style: const TextStyle(color: textWhite),
                decoration: _darkInputDecoration('Valor (Ex: 25.50)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),

              // 3. Tipo (Receita ou Despesa)
              // Container para dar fundo aos radios
              Container(
                decoration: BoxDecoration(
                  color: inputColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile(
                        title: const Text("Despesa", style: TextStyle(color: textWhite)),
                        value: "despesa",
                        groupValue: _selectedType,
                        activeColor: Colors.redAccent,
                        onChanged: (value) => setState(() => _selectedType = value.toString()),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile(
                        title: const Text("Receita", style: TextStyle(color: textWhite)),
                        value: "receita",
                        groupValue: _selectedType,
                        activeColor: Colors.greenAccent,
                        onChanged: (value) => setState(() => _selectedType = value.toString()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Categoria
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                dropdownColor: inputColor, // Menu dropdown escuro
                style: const TextStyle(color: textWhite), // Texto selecionado branco
                items: _categories.map((String category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (newValue) => setState(() => _selectedCategory = newValue!),
                decoration: _darkInputDecoration('Categoria'),
              ),
              const SizedBox(height: 20),

              // 5. Data
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: inputColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Data: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}",
                      style: const TextStyle(color: textWhite, fontSize: 16),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                          builder: (context, child) {
                            // Tema escuro para o calendário
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: accentBlue,
                                  onPrimary: textWhite,
                                  surface: inputColor,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      child: const Text("Mudar Data", style: TextStyle(color: accentBlue, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // 6. Botão Salvar
              Consumer<AddTransactionViewModel>(
                builder: (context, viewModel, child) {
                  return viewModel.isLoading
                      ? const CircularProgressIndicator(color: accentBlue)
                      : SizedBox(
                    width: double.infinity,
                    height: 50, // Botão mais alto
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentBlue,
                        foregroundColor: textWhite,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        final double? value = double.tryParse(_valueController.text.replaceAll(',', '.'));

                        if (_titleController.text.isEmpty || value == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Preencha título e valor corretamente"))
                          );
                          return;
                        }

                        bool success = await viewModel.addTransaction(
                          title: _titleController.text,
                          value: value,
                          category: _selectedCategory,
                          type: _selectedType,
                          date: _selectedDate,
                        );

                        if (success && context.mounted) {
                          Navigator.pop(context); // Volta para a Home
                        }
                      },
                      child: const Text("SALVAR", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/login_viewmodel.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // --- PALETA DE CORES (Mesma da HomeView) ---
  static const Color bgColor = Color(0xFF0D1216);      // Fundo
  static const Color inputColor = Color(0xFF181F26);   // Cor dos campos de texto
  static const Color accentBlue = Color(0xFF1E88E5);   // Azul do botão
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB0BEC5);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Estilo comum para os Inputs (para evitar repetição)
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textGrey),
      prefixIcon: Icon(icon, color: textGrey),
      filled: true,
      fillColor: inputColor, // Fundo do input escuro
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none, // Remove a linha da borda
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: accentBlue, width: 1), // Borda azul ao focar
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor, // Fundo escuro
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ícone / Logo com círculo de fundo
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: inputColor,
                  child: Icon(Icons.account_balance_wallet, size: 50, color: accentBlue),
                ),
                const SizedBox(height: 30),

                const Text(
                  'Controle de Gastos',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: textWhite // Texto branco
                  ),
                ),
                const SizedBox(height: 40),

                // Campo de E-mail
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: textWhite), // Texto digitado branco
                  cursorColor: accentBlue,
                  decoration: _inputDecoration('E-mail', Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                // Campo de Senha
                TextField(
                  controller: _passwordController,
                  style: const TextStyle(color: textWhite),
                  cursorColor: accentBlue,
                  decoration: _inputDecoration('Senha', Icons.lock_outline),
                  obscureText: true,
                ),
                const SizedBox(height: 30),

                // Lógica do Consumer (Botões e Estados)
                Consumer<LoginViewModel>(
                  builder: (context, viewModel, child) {
                    // Loading
                    if (viewModel.isLoading) {
                      return const Center(child: CircularProgressIndicator(color: accentBlue));
                    }

                    // Erro
                    if (viewModel.errorMessage != null) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          viewModel.errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Botão ENTRAR
                        ElevatedButton(
                          onPressed: () async {
                            bool success = await viewModel.login(
                              _emailController.text,
                              _passwordController.text,
                            );
                            if (success && context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const HomeView()),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: accentBlue, // Azul vibrante
                            foregroundColor: textWhite,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'ENTRAR',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Botão Criar Conta
                        TextButton(
                          onPressed: () async {
                            bool success = await viewModel.register(
                              _emailController.text,
                              _passwordController.text,
                            );
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Conta criada! Você já está logado.'),
                                    backgroundColor: Colors.green,
                                  )
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const HomeView()),
                              );
                            }
                          },
                          child: const Text(
                            'Criar conta',
                            style: TextStyle(color: accentBlue, fontSize: 16),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
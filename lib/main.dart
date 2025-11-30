import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Imports das ViewModels
import 'viewmodels/login_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/add_transaction_viewmodel.dart';

// Imports das Views
import 'views/login_view.dart';
import 'views/home_view.dart';

void main() async {
  // Garante a inicialização do Flutter antes do Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configuração do MultiProvider para Injeção de Dependência
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => AddTransactionViewModel()),
      ],
      child: MaterialApp(
        title: 'Controle de Gastos',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.grey[50], // Fundo levemente cinza
        ),
        // Define o wrapper de autenticação como tela inicial
        home: const AuthWrapper(),
      ),
    );
  }
}

// Widget responsável por decidir qual tela mostrar (Login ou Home)
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // Estado 1: Verificando se o usuário está logado (Loading)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Container(
              color: Colors.blue, // Fundo azul da marca
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                        Icons.account_balance_wallet,
                        size: 100,
                        color: Colors.white
                    ),
                    SizedBox(height: 24),
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Carregando seus gastos...",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Estado 2: Usuário logado -> Vai para Home
        if (snapshot.hasData) {
          return const HomeView();
        }

        // Estado 3: Usuário deslogado -> Vai para Login
        return const LoginView();
      },
    );
  }
}
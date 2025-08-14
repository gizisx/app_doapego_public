import 'package:app_doapego/screens/configuracoes.dart';
import 'package:app_doapego/screens/doar.dart';
import 'package:app_doapego/screens/editardoacao.dart';
import 'package:app_doapego/screens/verdoacao.dart';
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/cadastro.dart';
import 'package:app_doapego/screens/onboarding_screens.dart';
import 'package:app_doapego/screens/login.dart';
import 'package:app_doapego/screens/termos.dart';
import 'package:app_doapego/screens/verificar.dart';
import 'package:app_doapego/screens/recuperarsenha.dart';
import 'package:app_doapego/screens/novasenha.dart';
import 'package:app_doapego/screens/ajuda.dart';
import 'package:app_doapego/screens/home.dart';
import 'package:app_doapego/screens/minhasdoacoes.dart';
import 'package:app_doapego/screens/meuperfil.dart';

void main() {
  runApp(const DoapegoApp());
}

class WhiteGlowScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return GlowingOverscrollIndicator(
      color: Colors.white,
      axisDirection: details.direction,
      child: child,
    );
  }
}

class DoapegoApp extends StatelessWidget {
  const DoapegoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doapego',
      debugShowCheckedModeBanner: false,
      scrollBehavior: WhiteGlowScrollBehavior(),
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.white,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, color: AppColors.verdeEscuro1),
          bodyMedium: TextStyle(fontSize: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFE6005A), // rosa botão
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),

      // Aqui definimos a tela inicial via rota
      initialRoute: '/onboarding',

      // Aqui ficam todas as rotas
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => LoginPage(), // <- Isso aqui é essencial
        // você pode adicionar /home, /final, etc, conforme precisar
        '/cadastro': (context) => Cadastro(),
        '/configuracoes': (context) => const ConfiguracoesPage(),
        '/termos': (context) => const Termos(),
        '/doar': (context) => const Doar(),
        '/verdoacao': (context) => const VerDoacao(),
        '/editardoacao': (context) => const EditarDoacao(),
        '/verificar': (context) => VerificacaoEmailPage(),
        '/recuperarsenha': (context) => RecuperacaoSenhaPage(),
        '/novasenha': (context) => NovaSenhaPage(),
        '/ajuda': (context) => AjudaPage(),
        '/home': (context) => Home(),
        '/minhasdoacoes': (context) => MinhasDoacoes(),
        '/meuperfil': (context) => MeuPerfil(),
      },
    );
  }
}

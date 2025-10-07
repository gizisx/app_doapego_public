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
import 'package:app_doapego/screens/editarperfil.dart';
import 'package:app_doapego/screens/detalhesong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialização do Supabase
  await Supabase.initialize(
    url: 'https://dpheutistbbyckyfqugc.supabase.co', // URL do seu projeto
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRwaGV1dGlzdGJieWNreWZxdWdjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyNDI4NDYsImV4cCI6MjA3MTgxODg0Nn0.SnVFN1UK805uOFFmMP4E6T6YVIiyBt_Gi7lE_6eh4sI', // Chave pública do Supabase
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    debugPrint('Flutter Error: ${details.exception}');
  };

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

      initialRoute: '/onboarding',

      // Usando onGenerateRoute para aceitar argumentos dinamicamente
      onGenerateRoute: (settings) {
        if (settings.name == '/editarperfil') {
          final args = settings.arguments as Map<String, String>?;

          return MaterialPageRoute(
            builder:
                (context) => EditarPerfilPage(
                  id: int.tryParse(args?['id'] ?? '') ?? 0,
                  nome: args?['nome'] ?? '',
                  email: args?['email'] ?? '',
                  telefone: args?['telefone'] ?? '',
                  cpf: args?['cpf'] ?? '',
                  ativo: args?['ativo'] == 'true',
                  cep: args?['cep'] ?? '',
                  estado: args?['estado'] ?? '',
                  cidade: args?['cidade'] ?? '',
                  bairro: args?['bairro'] ?? '',
                  numero: args?['numero'] ?? '',
                  logradouro: args?['logradouro'] ?? '',
                  complemento: args?['complemento'] ?? '',
                  longitude: args?['longitude'] ?? '',
                  latitude: args?['latitude'] ?? '',
                  senha: args?['senha'] ?? '',
                ),
          );
        }

        if (settings.name == '/verificar') {
          return MaterialPageRoute(
            builder: (context) => const VerificacaoEmailPage(),
            settings: settings, // Passa os argumentos para a página
          );
        }

        if (settings.name == '/editarDoacao') {
          final args =
              settings.arguments as Map<String, dynamic>?; // pega os argumentos

          return MaterialPageRoute(
            builder:
                (context) => EditarDoacao(
                  doacaoId: args!['doacaoId'],
                  usuarioId: args['usuarioId'],
                  ongSelecionada: args['ongSelecionada'],
                  enderecoOngSelecionado: args['enderecoOngSelecionado'],
                ),
          );
        }

        // Rotas estáticas
        final routes = <String, WidgetBuilder>{
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => LoginPage(),
          '/cadastro': (context) => Cadastro(),
          '/configuracoes': (context) => const ConfiguracoesPage(),
          '/termos': (context) => const Termos(),
          '/doar': (context) => const Doar(),
          '/recuperarsenha': (context) => RecuperacaoSenhaPage(),
          '/novasenha': (context) => NovaSenhaPage(),
          '/ajuda': (context) => AjudaPage(),
          '/home': (context) => Home(),
          '/minhasdoacoes': (context) => MinhasDoacoes(),
          '/meuperfil': (context) => MeuPerfil(),
          '/detalhesong': (context) => const DetalhesOng(),
          '/detalhesong': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>?;
            print(
              '🟣 args recebidos: $args',
            ); // <-- Adiciona esse print pra ver no console
            return DetalhesOng(ongId: args?['id'], nomeOng: args?['nome']);
          },
        };

        if (routes.containsKey(settings.name)) {
          return MaterialPageRoute(builder: routes[settings.name]!);
        }

        // Página não encontrada
        return MaterialPageRoute(
          builder:
              (_) => const Scaffold(
                body: Center(child: Text('Página não encontrada')),
              ),
        );
      },
    );
  }
}

// lib/screens/register_screen.dart
import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';

class Cadastro extends StatelessWidget {
  const Cadastro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Center(
                
                child: Text(
                  'DOAPEGO',
                  style: TextStyle(
                     fontFamily: 'Nunito',
                    fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.amareloClaro,
                  ),
                ),
              ),

              const SizedBox(height: 50),
              const Center(
                child: Text(
                'CADASTRO',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppColors.verdeEscuro1,
                ),
              ),
              ),

              const SizedBox(height: 25),
              const Text('Nome completo', 
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.cinzaClaro,
                ),
              ),
              const TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Digite seu nome',
                ),
              ),

              const SizedBox(height: 25),
              const Text('E-mail'),
              const TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Digite seu e-mail',
                ),
                keyboardType: TextInputType.emailAddress,
              ),


              const SizedBox(height: 25),
              const Text('Senha'),
              const TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Digite sua senha',
                ),
                obscureText: true,
              ),

              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Aqui você pode colocar a lógica de cadastro depois
                    print('Usuário tentou se cadastrar');
                  },
                  child: const Text('Cadastrar'),
                ),
              ),
              
              const SizedBox(height: 24),
              const Center(
                child: Text('Já possui uma conta?'),
              ),
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/login'); // ajuste se necessário
                  },
                  child: const Text(
                    'Entrar',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

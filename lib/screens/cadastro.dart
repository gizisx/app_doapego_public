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

             
             // TEXTO DOAPEGO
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

             
             // TEXTO CADASTRO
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

              
              // 1 CAIXINHA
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


              // 2 CAIXINHA
              const SizedBox(height: 25),
              const Text('CPF',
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
                  hintText: '___.___.___-__',
                ),
                keyboardType: TextInputType.emailAddress,
              ),


              // 3 CAIXINHA
              const SizedBox(height: 25),
              const Text('E-mail',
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
                  hintText: 'Digite seu e-mail',
                ),
                keyboardType: TextInputType.emailAddress,
              ),


              // 4 CAIXINHA
              const SizedBox(height: 25),
              const Text('Senha',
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
                  hintText: 'Digite sua senha',
                ),
                obscureText: true,
              ),

              
               Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 100), // margem maior
             child: Center(
                child: SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    onPressed: () {
                      // ação de login
                      print('Usuário tentou se cadastrar');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      elevation: 0,
                    ),
                    child: const Text(
                      'CADASTRAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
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

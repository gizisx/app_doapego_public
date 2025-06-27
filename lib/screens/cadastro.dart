// lib/screens/register_screen.dart
import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';

class Cadastro extends StatelessWidget {
   Cadastro({super.key});

   final emailController = TextEditingController();

      bool isEmailValid(String email) {
        return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
      }

      final senhaController = TextEditingController();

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
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cinzaEscuro,
                ),
              ),
              const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Digite seu nome',
                      hintStyle: const TextStyle(
                        color: AppColors.cinzaClaro,
                        fontFamily: 'Poppins',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: AppColors.cinzaEscuro,
              ),


              // 2 CAIXINHA
              const SizedBox(height: 25),
              const Text('CPF',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cinzaEscuro,
              ),
              ),
  
              const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      hintText: '___.___.___-__',
                      hintStyle: const TextStyle(
                        color: AppColors.cinzaClaro,
                        fontFamily: 'Poppins',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    cursorColor: AppColors.cinzaEscuro,
                  ),


              // 3 CAIXINHA
              const SizedBox(height: 25),
              const Text('E-mail',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cinzaEscuro,
              ),
              ),
              const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Digite seu e-mail',
                      hintStyle: const TextStyle(
                        color: AppColors.cinzaClaro,
                        fontFamily: 'Poppins',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: AppColors.cinzaEscuro,
                  ),


              // 4 CAIXINHA
              const SizedBox(height: 25),
              const Text('Senha',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cinzaEscuro,
                  ),
              ),
              const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Digite sua senha',
                      hintStyle: const TextStyle(
                        color: AppColors.cinzaClaro,
                        fontFamily: 'Poppins',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.cinzaClaro),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: AppColors.cinzaEscuro,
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
             

              const SizedBox(height: 5),
              const Center(
                child: Text('Já possui uma conta?'),
              ),
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/login');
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


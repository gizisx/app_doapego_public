import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({Key? key}) : super(key: key);

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  int _selectedIndex = 2; // Perfil é o index 2

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/home');
    } else if (index == 1) {
      Navigator.pushNamed(context, '/doar');
    }
  }

  // Função genérica para exibir um diálogo de confirmação.
  Future<bool> _confirmAction() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // o usuário não pode fechar tocando fora
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text(
                'Confirmação',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: const Text(
                'Você tem certeza que deseja prosseguir?',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              actions: <Widget>[
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.vermelhoEscuro1,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: const Text(
                    'CANCELAR',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.verdeEscuro1,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                  child: const Text(
                    'CONFIRMAR',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  // Função para exibir uma mensagem de sucesso centralizada.
  Future<void> _showSuccessDialog(String message, VoidCallback onOk) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // o usuário não pode fechar tocando fora
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Sucesso',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
          ),
          content: Text(
            message,
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.verdeEscuro1,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onOk();
              },
              child: const Text(
                'OK',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            ),
          ],
        );
      },
    );
  }

  // Para logout, usa o mesmo diálogo de confirmação.
  Future<void> _logout() async {
    bool confirmed = await _confirmAction();
    if (!confirmed) return;
    try {
      // Implemente a lógica de logout aqui, por exemplo: await AuthService.logout();
      await _showSuccessDialog("Você saiu da conta com sucesso.", () {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Erro ao sair da conta. Tente novamente."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Para deleção de conta, usa o mesmo diálogo de confirmação.
  Future<void> _deleteAccount() async {
    bool confirmed = await _confirmAction();
    if (!confirmed) return;
    try {
      // Implemente a lógica para deletar a conta aqui, por exemplo: await AccountService.deleteAccount();
      await _showSuccessDialog("Conta deletada com sucesso.", () {
        Navigator.pushNamedAndRemoveUntil(context, '/cadastro', (route) => false);
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Erro ao deletar conta. Tente novamente."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obter as dimensões da tela
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Usar SingleChildScrollView para garantir que o conteúdo seja rolável em telas pequenas.
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // Use o mínimo da altura para preencher a tela.
              minHeight: screenHeight - 76, // 76 é a altura do BottomNavBar
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  const Center(
                    child: Text(
                      'DOAPEGO',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Nunito',
                        color: AppColors.amareloClaro,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Center(
                    child: Text(
                      'Configurações',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.verdeEscuro1,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Botões de configuração
                  ConfiguracaoBotao(
                    screenWidth: screenWidth,
                    icone: Icons.support_agent_outlined,
                    texto: 'FAQ & Ajuda',
                    onPressed: () {
                      Navigator.pushNamed(context, '/ajuda');
                    },
                  ),
                  ConfiguracaoBotao(
                    screenWidth: screenWidth,
                    icone: Icons.article_outlined,
                    texto: 'Termos e condições de uso',
                    onPressed: () {
                      Navigator.pushNamed(context, '/termos');
                    },
                  ),
                  ConfiguracaoBotao(
                    screenWidth: screenWidth,
                    icone: Icons.person_remove_outlined,
                    texto: 'Sair da conta',
                    onPressed: _logout,
                  ),
                  ConfiguracaoBotao(
                    screenWidth: screenWidth,
                    icone: Icons.no_accounts_outlined,
                    texto: 'Deletar conta',
                    onPressed: _deleteAccount,
                  ),
                  // Exemplo adicional para teste
                  ConfiguracaoBotao(
                    screenWidth: screenWidth,
                    icone: Icons.toys,
                    texto: 'Apenas teste',
                    onPressed: () {
                      Navigator.pushNamed(context, '/verdoacao');              
                    },
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Text(
                      '© Doapego, 2025',
                      style: TextStyle(fontSize: 16, color: AppColors.cinzaClaro),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.verdeEscuro1,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          selectedFontSize: 16,
          unselectedFontSize: 14,
          iconSize: 32,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
              ),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 1 ? Icons.volunteer_activism : Icons.volunteer_activism_outlined,
              ),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 2 ? Icons.person : Icons.person_outline,
              ),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

class ConfiguracaoBotao extends StatelessWidget {
  final IconData icone;
  final String texto;
  final VoidCallback onPressed;
  final double screenWidth;

  const ConfiguracaoBotao({
    Key? key,
    required this.icone,
    required this.texto,
    required this.onPressed,
    required this.screenWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Usamos 90% da largura da tela para os botões e 5% de margem em cada lado.
    final buttonWidth = screenWidth * 0.9;
    final horizontalMargin = screenWidth * 0.05;
    return Container(
      width: buttonWidth,
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cinza, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(
              icone,
              color: const Color(0xFFD83A6A),
              size: 24,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF4A4A4A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
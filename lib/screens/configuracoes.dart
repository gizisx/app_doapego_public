import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:app_doapego/services/account_service.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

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
      Navigator.pushNamed(context, '/minhasdoacoes');
    }
  }

  // Função genérica para exibir um diálogo de confirmação.
  Future<bool> _confirmAction(String message) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Atenção!",
                message: message,
                type: PopupType.warning,
                onCancel: () => Navigator.of(context).pop(false),
                onConfirm: () => Navigator.of(context).pop(true),
              ),
        ) ??
        false;
  }

  // Função para exibir uma mensagem de sucesso centralizada.
  Future<void> _showSuccessDialog(String message, VoidCallback onOk) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: "Sucesso!",
            message: message,
            type: PopupType.success,
            onConfirm: () {
              Navigator.of(context).pop();
              onOk();
            },
          ),
    );
  }

  // Para logout, usa o mesmo diálogo de confirmação.
  Future<void> _logout() async {
    bool confirmed = await _confirmAction(
      "Você tem certeza que deseja sair da conta?",
    );
    if (!confirmed) return;

    try {
      // await AuthService.logout();
      await _showSuccessDialog("Você saiu da conta com sucesso.", () {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      });
    } catch (error) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Erro ao sair da conta. Tente novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
    }
  }

  // Para desativação de conta, usa o mesmo diálogo de confirmação.
  Future<void> _deleteAccount() async {
    bool confirmed = await _confirmAction(
      "Você tem certeza que deseja deletar a conta?",
    );
    if (!confirmed) return;

    try {
      bool success = await AccountService.deactivateAccount();
      if (success) {
        await _showSuccessDialog("Conta deletada com sucesso.", () {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        });
      } else {
        throw Exception('Falha ao desativar conta');
      }
    } catch (error) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Erro ao deletar conta. Tente novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obter as dimensões da tela
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: Colors.white,
      
      // AppBar com sombra sutil
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.0),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 100,
            leadingWidth: 72,
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.cinzaEscuro3,
                size: 24,
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/meuperfil');
              },
            ),
            titleSpacing: 0,
            title: const Text(
              'DOAPEGO',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.amareloClaro,
              ),
            ),
            centerTitle: true,
          ),
        ),
      ),
      
      body: SafeArea(
        // Usar SingleChildScrollView para garantir que o conteúdo seja rolável em telas pequenas.
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // Use o mínimo da altura para preencher a tela.
              minHeight: screenHeight - 176, // Ajustado para considerar AppBar
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: isSmallScreen ? 8 : 16,
                    ),
                    child: Center(
                      child: Text(
                        'Configurações',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: isSmallScreen ? 24 : 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.verdeEscuro1,
                        ),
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
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Text(
                      '© Doapego, 2025',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.cinzaClaro,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      // Bottom Navigation Bar
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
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
    super.key,
    required this.icone,
    required this.texto,
    required this.onPressed,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos 90% da largura da tela para os botões e 5% de margem em cada lado.
    final buttonWidth = screenWidth * 0.9;
    final horizontalMargin = screenWidth * 0.05;
    return Container(
      width: buttonWidth,
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cinza, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.4),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.cinzaEscuro2,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(icone, color: const Color(0xFFD83A6A), size: 24),
            const SizedBox(width: 24),
            Expanded(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.cinzaEscuro,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

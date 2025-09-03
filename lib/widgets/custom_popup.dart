import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart'; // ajuste o caminho se necessário

enum PopupType { success, error, confirm }

class CustomPopup extends StatelessWidget {
  final String title;
  final String message;
  final PopupType type;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const CustomPopup({
    super.key,
    required this.title,
    required this.message,
    required this.type,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔴 TÍTULO
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color:
                    type == PopupType.success
                        ? AppColors.verdeEscuro1
                        : AppColors.vermelhoEscuro1,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // 📝 MENSAGEM
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.cinzaEscuro,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),

            // 🔹 DIVISOR ACIMA DO BOTÃO
            if (type != PopupType.confirm)
              Container(
                width: double.infinity, // cobre toda a largura do diálogo
                height: 1,
                color: const Color.fromARGB(255, 168, 168, 168),
                margin: const EdgeInsets.only(
                  top: 24,
                  bottom: 8,
                ), // espaçamento
              ),

            // ✅ BOTÕES
            if (type == PopupType.confirm)
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed:
                          onConfirm ?? () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.cinzaEscuro,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        "SIM",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: Colors.grey[300]),
                  Expanded(
                    child: TextButton(
                      onPressed:
                          onCancel ?? () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.cinzaEscuro,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        "NÃO",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: onConfirm ?? () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.cinzaEscuro,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

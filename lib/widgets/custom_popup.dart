import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

enum PopupType { success, error, warning }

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

  Color _getTitleColor() {
    switch (type) {
      case PopupType.success:
        return AppColors.verdeEscuro1;
      case PopupType.error:
      case PopupType.warning:
        return AppColors.vermelhoEscuro1;
    }
  }

  String _getButtonLabel() {
    switch (type) {
      case PopupType.success:
        return "OK";
      case PopupType.error:
        return "OK";
      case PopupType.warning:
        return ""; // handled separately
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // conteúdo
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // título colorido
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _getTitleColor(),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),

                // mensagem
                Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: AppColors.cinzaEscuro,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Colors.grey),

          // botões
          if (type == PopupType.warning)
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: onCancel ?? () => Navigator.pop(context),
                    child: const Text(
                      "Cancelar",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                  ),
                ),
                Container(width: 1, height: 48, color: Colors.grey),
                Expanded(
                  child: TextButton(
                    onPressed: onConfirm ?? () => Navigator.pop(context),
                    child: Text(
                      "Confirmar",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getTitleColor(),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: onConfirm ?? () => Navigator.pop(context),
                child: Text(
                  _getButtonLabel(),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getTitleColor(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class CustomPopup {
  /// Show a modal popup styled like your design (big center card + big button(s)).
  /// - If [cancelText] is provided, shows two buttons (cancel + confirm).
  /// - [onConfirm] / [onCancel] are callbacks executed AFTER the popup is dismissed.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'OK',
    VoidCallback? onConfirm,
    String? cancelText,
    VoidCallback? onCancel,
    Color titleColor = const Color(0xFFCE153A), // cor de destaque (vermelho)
    bool barrierDismissible = false,
    bool autoClose = false,
    Duration autoCloseDuration = const Duration(seconds: 2),
  }) async {
    // Define o conteúdo do dialog (estilo consistente com a imagem)
    final dialog = Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Espaçamento interno e conteúdo texto
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                children: [
                  Text(
                    title.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: titleColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Divider(height: 1, thickness: 1, color: Colors.grey.shade300),

            // Botões largos na base (um ou dois)
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  if (cancelText != null) // botão CANCEL (esquerda)
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(18),
                            ),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).pop();
                          if (onCancel != null) onCancel();
                        },
                        child: Text(
                          cancelText.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),

                  // botão CONFIRM (direita ou único)
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape:
                            cancelText != null
                                ? const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                    bottomRight: Radius.circular(18),
                                  ),
                                )
                                : const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(18),
                                    bottomRight: Radius.circular(18),
                                  ),
                                ),
                      ),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        if (onConfirm != null) onConfirm();
                      },
                      child: Text(
                        confirmText.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Em alguns casos (especialmente Web) chamar showDialog no próximo frame evita
    // problemas de contexto/erro. Usamos Future.delayed(Duration.zero).
    Future.delayed(Duration.zero, () {
      showDialog(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (_) => dialog,
      );
    });

    // Se autoClose for true, fechamos automaticamente depois do tempo
    if (autoClose) {
      await Future.delayed(autoCloseDuration);
      // tenta fechar (se ainda aberto)
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }
}

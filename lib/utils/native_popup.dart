import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

enum PopupType { success, error, alert, confirm }

class CustomPopup {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required String buttonText,
    PopupType type = PopupType.alert,
    VoidCallback? onButtonPressed,
    bool showCancelButton = false,
    String? cancelButtonText,
  }) async {
    if (kIsWeb || Platform.isAndroid) {
      // Material popup
      return showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                title.toUpperCase(),
                style: TextStyle(
                  color:
                      type == PopupType.success
                          ? Colors.green
                          : type == PopupType.error
                          ? Colors.red
                          : Colors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: Text(message, textAlign: TextAlign.center),
              actions: [
                if (showCancelButton)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      cancelButtonText ?? 'Cancelar',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onButtonPressed != null) onButtonPressed();
                  },
                  child: Text(
                    buttonText.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
      );
    } else if (Platform.isIOS) {
      // iOS popup
      return showCupertinoDialog(
        context: context,
        builder:
            (_) => CupertinoAlertDialog(
              title: Text(
                title.toUpperCase(),
                style: TextStyle(
                  color:
                      type == PopupType.success
                          ? Colors.green
                          : type == PopupType.error
                          ? Colors.red
                          : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(message, textAlign: TextAlign.center),
              ),
              actions: [
                if (showCancelButton)
                  CupertinoDialogAction(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(cancelButtonText ?? 'Cancelar'),
                  ),
                CupertinoDialogAction(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onButtonPressed != null) onButtonPressed();
                  },
                  child: Text(buttonText),
                ),
              ],
            ),
      );
    }
  }
}

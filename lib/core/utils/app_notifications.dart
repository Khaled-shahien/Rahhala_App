import 'package:flutter/material.dart';

void showAppNotification({
  required BuildContext context,
  required String title,
  required String message,
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final color = isError ? Colors.redAccent : Colors.green;

  final icon = isError ? Icons.error_outline : Icons.check_circle_outline;

  // Only the newest message matters, so it does not wait for older ones.
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      )),
                ],
              ),
            ),
          ],
        ),
        duration: Duration(seconds: onAction == null ? 4 : 8),
        persist: false,
        action: onAction == null || actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onAction,
              ),
      ),
    );
}

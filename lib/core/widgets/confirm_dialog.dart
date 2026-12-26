import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// Asks before something that cannot be taken back. Returns whether the
/// person agreed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String actionLabel,
  String? message,
  bool isDestructive = false,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(actionLabel),
          ),
        ],
      );
    },
  );
  return answer ?? false;
}

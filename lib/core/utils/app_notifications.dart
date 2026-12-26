import 'package:flutter/material.dart';

enum NoticeKind { success, info, error }

/// The place of the app where notices are shown.
final GlobalKey<ScaffoldMessengerState> appMessengerKey = GlobalKey();

/// Takes every notice away. At the end of a session an "Undo" would write into
/// the trips of the next person.
void clearNotices() => appMessengerKey.currentState?.clearSnackBars();

/// Shows a short message at the bottom of the page.
void showAppNotification({
  required BuildContext context,
  required String title,
  String? message,
  NoticeKind kind = NoticeKind.success,
  String? actionLabel,
  VoidCallback? onAction,
}) =>
    showNoticeOn(
      ScaffoldMessenger.of(context),
      title: title,
      message: message,
      kind: kind,
      actionLabel: actionLabel,
      onAction: onAction,
    );

/// As [showAppNotification], for an answer that may arrive after its page has
/// gone: the [messenger] was looked up before.
void showNoticeOn(
  ScaffoldMessengerState messenger, {
  required String title,
  String? message,
  NoticeKind kind = NoticeKind.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  // Only the newest message matters, so it does not wait for older ones.
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: _Notice(title: title, message: message, kind: kind),
        duration: Duration(seconds: onAction == null ? 4 : 8),
        persist: false,
        // A short action stays beside the text.
        actionOverflowThreshold: 0.45,
        action: onAction == null || actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.message,
    required this.kind,
  });

  final String title;
  final String? message;
  final NoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onInverseSurface;
    final text = message?.trim() ?? '';
    return Row(
      children: [
        Icon(
          switch (kind) {
            NoticeKind.success => Icons.check_circle_outline,
            NoticeKind.info => Icons.info_outline,
            NoticeKind.error => Icons.error_outline,
          },
          color:
              kind == NoticeKind.error ? ink : theme.colorScheme.inversePrimary,
          size: 26,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(color: ink),
              ),
              if (text.isNotEmpty)
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

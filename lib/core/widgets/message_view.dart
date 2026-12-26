import 'package:flutter/material.dart';

/// What a page shows when it has nothing else to show: an empty list, an
/// error or a missing sign-in, with the way to go on.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.title,
    this.icon,
    this.picture,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final String title;
  final IconData? icon;

  /// Shown instead of [icon].
  final Widget? picture;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (picture != null)
                picture!
              else if (icon != null)
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(icon, size: 34, color: colors.onPrimaryContainer),
                ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 24),
                actionIcon == null
                    ? FilledButton(
                        onPressed: onAction,
                        child: Text(actionLabel!),
                      )
                    : FilledButton.icon(
                        onPressed: onAction,
                        icon: Icon(actionIcon),
                        label: Text(actionLabel!),
                      ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

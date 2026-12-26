import 'package:flutter/material.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';

/// One page of questions about a trip, with the way on always in sight.
class QuestionPage extends StatelessWidget {
  const QuestionPage({
    super.key,
    required this.children,
    required this.actionLabel,
    required this.onAction,
  });

  final List<Widget> children;
  final String actionLabel;

  /// Null while an answer is missing.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: PageWidth(
                  maxWidth: 560,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
            PageWidthBar(
              child: FilledButton(
                onPressed: onAction,
                child: Text(actionLabel, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      );
}

class QuestionTitle extends StatelessWidget {
  const QuestionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
}

/// A field that opens a list to choose from.
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.icon,
    required this.hint,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String hint;

  /// What was chosen, or null.
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          decoration: InputDecoration(
            prefixIcon: Icon(icon),
            suffixIcon: const Icon(Icons.expand_more_rounded),
          ),
          child: Text(
            value ?? hint,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: value == null ? colors.onSurfaceVariant : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// One of a few answers.
class AnswerTile extends StatelessWidget {
  const AnswerTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.detail,
  });

  final String label;
  final String? detail;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = isSelected ? colors.onPrimaryContainer : colors.onSurface;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: Material(
        color:
            isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: ink),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style:
                            theme.textTheme.titleMedium?.copyWith(color: ink),
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 22,
                  color: isSelected ? colors.primary : colors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

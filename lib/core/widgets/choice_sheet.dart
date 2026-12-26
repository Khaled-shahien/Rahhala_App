import 'package:flutter/material.dart';

/// One answer of a [showChoiceSheet].
class Choice<T> {
  const Choice(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Asks for one of a few answers. Returns null when the sheet is closed.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  T? selected,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                for (final choice in choices)
                  ListTile(
                    selected: choice.value == selected,
                    selectedColor: colors.primary,
                    leading: choice.icon == null ? null : Icon(choice.icon),
                    title: Text(choice.label),
                    trailing: choice.value == selected
                        ? Icon(Icons.check_rounded, color: colors.primary)
                        : null,
                    onTap: () => Navigator.pop(context, choice.value),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );

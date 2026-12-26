import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// The number of days of a trip, with a button for less and one for more.
class DaysField extends StatelessWidget {
  const DaysField({
    super.key,
    required this.days,
    required this.minDays,
    required this.maxDays,
    required this.onChanged,
  });

  final int days;
  final int minDays;
  final int maxDays;
  final ValueChanged<int> onChanged;

  void _change(int days) {
    HapticFeedback.selectionClick();
    onChanged(days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            IconButton.filledTonal(
              onPressed: days > minDays ? () => _change(days - 1) : null,
              tooltip: l10n.tripFewerDays,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.tripHistoryDaysCount(days),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: days < maxDays ? () => _change(days + 1) : null,
              tooltip: l10n.tripMoreDays,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

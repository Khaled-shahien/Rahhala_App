import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/text_search.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/domain/packing_ideas.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// What to take on a trip, ticked off while packing. It needs the
/// [TripPlanCubit] of the trip above it.
class PackingListScreen extends StatefulWidget {
  const PackingListScreen({super.key});

  /// Opens the list of the trip that [context] shows.
  static Future<void> open(BuildContext context) {
    final cubit = context.read<TripPlanCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const PackingListScreen(),
        ),
      ),
    );
  }

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  final TextEditingController _name = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _change(List<PackingItem> Function(List<PackingItem> items) change) =>
      unawaited(context.read<TripPlanCubit>().changeCompanion(
            (companion) => companion.withPacking(change(companion.packing)),
          ));

  void _addTyped() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final items = context.read<TripPlanCubit>().state.trip.companion.packing;
    if (_contains(items, name)) {
      showAppNotification(
        context: context,
        title: context.l10n.packingAlreadyThere(isolate(name)),
        kind: NoticeKind.info,
      );
      return;
    }
    _name.clear();
    // Ready for the next thing.
    _focus.requestFocus();
    _add([name]);
  }

  void _add(List<String> names) => _change(
        (items) => [
          ...items,
          for (final name in names)
            if (!_contains(items, name)) PackingItem(name),
        ],
      );

  void _toggle(PackingItem item, bool isPacked) => _change(
        (items) => [
          for (final other in items)
            other.name == item.name
                ? PackingItem(item.name, isPacked: isPacked)
                : other,
        ],
      );

  void _remove(PackingItem item, int index) {
    final cubit = context.read<TripPlanCubit>();
    _change((items) => [...items.where((other) => other.name != item.name)]);
    showAppNotification(
      context: context,
      title: context.l10n
          .packingRemoved(isolate(_translated(context.l10n, item.name))),
      actionLabel: context.l10n.commonUndo,
      onAction: () => unawaited(cubit.changeCompanion(
        (companion) => _contains(companion.packing, item.name)
            ? companion
            : companion.withPacking([
                ...companion.packing.take(index),
                item,
                ...companion.packing.skip(index),
              ]),
      )),
    );
  }

  static bool _contains(List<PackingItem> items, String name) =>
      items.any((item) => _key(item.name) == _key(name));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.packingTitle)),
      body: SafeArea(
        top: false,
        child: PageWidth(
          child: BlocBuilder<TripPlanCubit, TripPlanState>(
            builder: (context, state) {
              final companion = state.trip.companion;
              final items = companion.packing;
              final ideas = [
                for (final idea in packingIdeasFor(state.trip))
                  if (!_contains(items, packingIdeaName(l10n, idea)))
                    packingIdeaName(l10n, idea),
              ];
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  if (items.isNotEmpty) ...[
                    PackingProgress(companion: companion),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _name,
                    focusNode: _focus,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 60,
                    onSubmitted: (_) => _addTyped(),
                    decoration: InputDecoration(
                      labelText: l10n.packingAddLabel,
                      counterText: '',
                      suffixIcon: IconButton(
                        onPressed: _addTyped,
                        tooltip: l10n.packingAdd,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final (index, item) in items.indexed)
                    _PackingTile(
                      key: ValueKey(item.name),
                      item: item,
                      onChanged: (isPacked) => _toggle(item, isPacked),
                      onRemove: () => _remove(item, index),
                    ),
                  if (ideas.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.packingIdeas,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _add(ideas),
                          child: Text(l10n.packingAddAll),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final name in ideas)
                          ActionChip(
                            avatar: const Icon(Icons.add_rounded, size: 18),
                            label: Text(name),
                            onPressed: () => _add([name]),
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// How much is in the bag.
class PackingProgress extends StatelessWidget {
  const PackingProgress({super.key, required this.companion});

  final TripCompanion companion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = companion.packing.length;
    final packed = companion.packedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          packed == total
              ? context.l10n.packingDone
              : context.l10n.packingProgress(packed, total),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : packed / total,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

/// The ideas by their names in every language. The list keeps the words of the
/// language it was made in.
final Map<String, PackingIdea> _ideasByName = {
  for (final locale in AppLocalizations.supportedLocales)
    for (final idea in PackingIdea.values)
      foldForSearch(packingIdeaName(lookupAppLocalizations(locale), idea)):
          idea,
};

/// The same for the names of one thing in all languages.
Object _key(String name) {
  final text = foldForSearch(name);
  return _ideasByName[text] ?? text;
}

/// [name] in the language of the app, when it is one of the ideas.
String _translated(AppLocalizations l10n, String name) {
  final idea = _ideasByName[foldForSearch(name)];
  return idea == null ? name : packingIdeaName(l10n, idea);
}

class _PackingTile extends StatelessWidget {
  const _PackingTile({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final PackingItem item;
  final ValueChanged<bool> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = _translated(context.l10n, item.name);
    return Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            value: item.isPacked,
            onChanged: (value) => onChanged(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(
              name,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: item.isPacked ? colors.onSurfaceVariant : null,
                decoration: item.isPacked ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: onRemove,
          tooltip: context.l10n.packingRemove(isolate(name)),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}

String packingIdeaName(AppLocalizations l10n, PackingIdea idea) =>
    switch (idea) {
      PackingIdea.documents => l10n.packingDocuments,
      PackingIdea.money => l10n.packingMoney,
      PackingIdea.charger => l10n.packingCharger,
      PackingIdea.powerBank => l10n.packingPowerBank,
      PackingIdea.medicines => l10n.packingMedicines,
      PackingIdea.clothes => l10n.packingClothes,
      PackingIdea.walkingShoes => l10n.packingWalkingShoes,
      PackingIdea.toiletries => l10n.packingToiletries,
      PackingIdea.jacket => l10n.packingJacket,
      PackingIdea.umbrella => l10n.packingUmbrella,
      PackingIdea.sunscreen => l10n.packingSunscreen,
      PackingIdea.hat => l10n.packingHat,
      PackingIdea.swimwear => l10n.packingSwimwear,
      PackingIdea.bookingCopies => l10n.packingBookingCopies,
      PackingIdea.plugAdapter => l10n.packingPlugAdapter,
    };

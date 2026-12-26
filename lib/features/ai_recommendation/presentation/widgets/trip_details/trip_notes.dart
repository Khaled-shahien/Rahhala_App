import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';

/// The advice at the end of a plan and the numbers to call for help.
class TripNotes extends StatelessWidget {
  const TripNotes({super.key, required this.plan});

  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contacts = plan.emergencyContacts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.budgetTips.trim().isNotEmpty)
          _Tip(
            icon: Icons.savings_outlined,
            title: l10n.tripDetailsBudgetTips,
            text: plan.budgetTips,
          ),
        if (plan.travelTips.trim().isNotEmpty)
          _Tip(
            icon: Icons.lightbulb_outline_rounded,
            title: l10n.tripDetailsTravelTips,
            text: plan.travelTips,
          ),
        if (contacts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              l10n.tripDetailsEmergencyContacts,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final contact in contacts) _Contact(contact: contact),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(text, textDirection: textDirectionOf(text)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.contact});

  final EmergencyContact contact;

  @override
  Widget build(BuildContext context) {
    final EmergencyContact(:label, :number) = contact;
    final phone = phoneNumberIn(number.isEmpty ? label : number);
    return ListTile(
      leading: const Icon(Icons.emergency_outlined),
      title: Text(label),
      subtitle: number.isEmpty ? null : Text(isolate(number)),
      trailing: phone == null
          ? null
          : Icon(
              Icons.call_outlined,
              color: Theme.of(context).colorScheme.primary,
              semanticLabel: context.l10n.tripCall,
            ),
      onTap:
          phone == null ? null : () => openExternal(context, phoneUri(phone)),
    );
  }
}

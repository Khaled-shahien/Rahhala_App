import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// How long ago [moment] was, in days, and the date itself after a week.
String pastDay(BuildContext context, DateTime moment, {DateTime? now}) {
  final local = moment.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  // In UTC every day has 24 hours, so summer time cannot move the count.
  final days = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(local.year, local.month, local.day))
      .inDays;
  if (days >= 0 && days <= 7) return context.l10n.dayAgo(days);
  return shortDate(context, local);
}

/// A date such as "5 Jan 2027" in the language of the app.
String shortDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .format(date);

/// A day of a trip such as "Mon, 5 Jan".
String weekdayDate(BuildContext context, DateTime date) =>
    DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag())
        .format(date);

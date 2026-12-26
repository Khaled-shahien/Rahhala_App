import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// Things that travelers often take. The app offers the ones that fit a trip.
enum PackingIdea {
  documents,
  money,
  charger,
  powerBank,
  medicines,
  clothes,
  walkingShoes,
  toiletries,
  jacket,
  umbrella,
  sunscreen,
  hat,
  swimwear,
  bookingCopies,
  plugAdapter,
}

/// What to offer for [trip]: what everyone needs, then what the season, the
/// interests and the length ask for.
List<PackingIdea> packingIdeasFor(Trip trip) {
  final season = _seasonOf(trip);
  final interests = {
    for (final interest in trip.request?.interests ?? const <String>[])
      interest.toLowerCase(),
  };
  final isInEgypt = trip.country.toLowerCase() == 'egypt';
  final goesOutside = interests.isEmpty ||
      interests.any((interest) =>
          interest.contains('nature') ||
          interest.contains('adventure') ||
          interest.contains('histor') ||
          interest.contains('hidden'));
  final isWarm = season == 'summer' || (isInEgypt && season != 'winter');

  return [
    PackingIdea.documents,
    PackingIdea.money,
    PackingIdea.charger,
    PackingIdea.clothes,
    PackingIdea.toiletries,
    PackingIdea.medicines,
    if (goesOutside) PackingIdea.walkingShoes,
    if (goesOutside) PackingIdea.powerBank,
    if (isWarm) ...[PackingIdea.sunscreen, PackingIdea.hat],
    if (season == 'summer') PackingIdea.swimwear,
    if (season == 'winter') PackingIdea.jacket,
    if (!isInEgypt && season != 'summer') PackingIdea.umbrella,
    if (!isInEgypt) ...[PackingIdea.plugAdapter, PackingIdea.bookingCopies],
  ];
}

/// The season that was asked for. Trips inside Egypt are planned without one,
/// so there it comes from the date.
String _seasonOf(Trip trip) {
  final asked = trip.request?.season.toLowerCase() ?? '';
  if (asked.isNotEmpty) return asked;
  return switch (trip.companion.startDate?.month) {
    12 || 1 || 2 => 'winter',
    3 || 4 || 5 => 'spring',
    6 || 7 || 8 => 'summer',
    9 || 10 || 11 => 'autumn',
    _ => '',
  };
}

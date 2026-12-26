import 'package:equatable/equatable.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';

/// What the traveler adds to a plan while getting ready and on the way.
class TripCompanion extends Equatable {
  const TripCompanion({
    this.startDate,
    this.visited = const {},
    this.previousVisited = const {},
    this.packing = const [],
  });

  /// The first day, without a time.
  final DateTime? startDate;

  /// The stops that are done, as [stopKey].
  final Set<String> visited;

  /// [visited] of the plan that the last new version replaced.
  final Set<String> previousVisited;
  final List<PackingItem> packing;

  /// Names a stop by its place in the plan: the day and the stop of the day,
  /// both counted from 0.
  static String stopKey(int day, int stop) => '$day-$stop';

  bool isVisited(int day, int stop) => visited.contains(stopKey(day, stop));

  int get packedCount => packing.where((item) => item.isPacked).length;

  TripCompanion startingOn(DateTime? date) => TripCompanion(
        startDate:
            date == null ? null : DateTime(date.year, date.month, date.day),
        visited: visited,
        previousVisited: previousVisited,
        packing: packing,
      );

  TripCompanion withStop(int day, int stop, {required bool isVisited}) {
    final key = stopKey(day, stop);
    return _copyWith(
      visited: isVisited
          ? {...visited, key}
          : visited.where((other) => other != key).toSet(),
    );
  }

  TripCompanion withPacking(List<PackingItem> packing) =>
      _copyWith(packing: packing);

  /// The stops of a new plan are other places, so none of them is done.
  TripCompanion forNewPlan() =>
      _copyWith(visited: const {}, previousVisited: visited);

  TripCompanion forPreviousPlan() =>
      _copyWith(visited: previousVisited, previousVisited: const {});

  TripCompanion _copyWith({
    Set<String>? visited,
    Set<String>? previousVisited,
    List<PackingItem>? packing,
  }) =>
      TripCompanion(
        startDate: startDate,
        visited: visited ?? this.visited,
        previousVisited: previousVisited ?? this.previousVisited,
        packing: packing ?? this.packing,
      );

  factory TripCompanion.fromJson(Map<String, dynamic> json) => TripCompanion(
        startDate: DateTime.tryParse(readString(json['startDate'])),
        visited: readStringList(json['visited']).toSet(),
        previousVisited: readStringList(json['previousVisited']).toSet(),
        packing: [
          for (final item in readMapList(json['packing']))
            if (readString(item['name']).isNotEmpty) PackingItem.fromJson(item),
        ],
      );

  Map<String, dynamic> toJson() => {
        'startDate': startDate == null ? null : _dateText(startDate!),
        'visited': visited.toList(),
        'previousVisited': previousVisited.toList(),
        'packing': [for (final item in packing) item.toJson()],
      };

  /// Only the day, so that a trip does not move with the time zone.
  static String _dateText(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [startDate, visited, previousVisited, packing];
}

/// One thing of the packing list. Its name is unique in the list.
class PackingItem extends Equatable {
  const PackingItem(this.name, {this.isPacked = false});

  factory PackingItem.fromJson(Map<String, dynamic> json) => PackingItem(
        readString(json['name']),
        isPacked: readBool(json['isPacked']),
      );

  final String name;
  final bool isPacked;

  Map<String, dynamic> toJson() => {'name': name, 'isPacked': isPacked};

  @override
  List<Object?> get props => [name, isPacked];
}

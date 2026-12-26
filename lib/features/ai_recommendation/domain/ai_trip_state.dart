import 'package:equatable/equatable.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/trip_option.dart';

/// The answers given so far.
class AiTripState extends Equatable {
  const AiTripState({
    this.destination,
    this.totalDays = 3,
    this.selectedMonth,
    this.selectedRange,
    this.selectedInterests = const [],
    this.tripOptions = const TripOptionsConfig.empty(),
  });

  /// English name of the country, which is what the API understands.
  final String? destination;
  final int totalDays;

  /// One of `Winter`, `Spring`, `Summer`, `Autumn`.
  final String? selectedMonth;

  /// Label of the chosen budget option.
  final String? selectedRange;

  /// Labels of the chosen interests.
  final List<String> selectedInterests;
  final TripOptionsConfig tripOptions;

  AiTripState copyWith({
    String? destination,
    int? totalDays,
    String? selectedMonth,
    String? selectedRange,
    List<String>? selectedInterests,
    TripOptionsConfig? tripOptions,
  }) {
    return AiTripState(
      destination: destination ?? this.destination,
      totalDays: totalDays ?? this.totalDays,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedRange: selectedRange ?? this.selectedRange,
      selectedInterests: selectedInterests ?? this.selectedInterests,
      tripOptions: tripOptions ?? this.tripOptions,
    );
  }

  @override
  List<Object?> get props => [
        destination,
        totalDays,
        selectedMonth,
        selectedRange,
        selectedInterests,
        tripOptions,
      ];
}

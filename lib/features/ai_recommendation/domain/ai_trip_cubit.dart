import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_state.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/repositories/trip_options_repository.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// The questions of a general trip: country, days, season, budget, interests.
class AiTripCubit extends Cubit<AiTripState> {
  AiTripCubit({required TripOptionsRepository tripOptionsRepository})
      : _tripOptionsRepository = tripOptionsRepository,
        super(const AiTripState());

  final TripOptionsRepository _tripOptionsRepository;

  List<String> get budgetRanges => state.tripOptions.budgetRanges
      .map((option) => option.label)
      .toList(growable: false);

  List<String> get availableInterests => state.tripOptions.interests
      .map((option) => option.label)
      .toList(growable: false);

  Future<void> init() async {
    final options = await _tripOptionsRepository.getTripOptions();
    if (!isClosed) emit(state.copyWith(tripOptions: options));
  }

  void updateDestination(String country) =>
      emit(state.copyWith(destination: country));

  void updateDays(int days) {
    final options = state.tripOptions;
    emit(state.copyWith(
      totalDays: days.clamp(options.minDays, options.maxDays),
    ));
  }

  void selectMonth(String? season) =>
      emit(state.copyWith(selectedMonth: season));

  void selectRange(String range) => emit(state.copyWith(selectedRange: range));

  void toggleInterest(String interest) {
    final interests = [...state.selectedInterests];
    if (!interests.remove(interest)) interests.add(interest);
    emit(state.copyWith(selectedInterests: interests));
  }

  /// What to ask the planner for, or null while an answer is missing.
  TripRequest? toRequest() {
    final country = state.destination?.trim() ?? '';
    final season = state.selectedMonth?.trim() ?? '';
    final budget = state.tripOptions.budgetRanges
        .where((option) => option.label == state.selectedRange)
        .firstOrNull;
    if (country.isEmpty ||
        season.isEmpty ||
        budget == null ||
        state.selectedInterests.isEmpty) {
      return null;
    }
    return TripRequest(
      place: country,
      numberOfDays: state.totalDays,
      budget: budget.value,
      interests: state.selectedInterests,
      season: season.toLowerCase(),
    );
  }
}

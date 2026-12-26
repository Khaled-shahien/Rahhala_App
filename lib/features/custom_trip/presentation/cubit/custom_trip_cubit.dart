import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

class CustomTripState extends Equatable {
  const CustomTripState({this.selectedRegion, this.numberOfDays = 1});

  /// English name of the governorate, which is what the API understands.
  final String? selectedRegion;
  final int numberOfDays;

  @override
  List<Object?> get props => [selectedRegion, numberOfDays];
}

/// The questions of a trip inside Egypt: governorate and days.
class CustomTripCubit extends Cubit<CustomTripState> {
  CustomTripCubit() : super(const CustomTripState());

  static const int minDays = 1;
  static const int maxDays = 30;

  void updateRegion(String region) => emit(CustomTripState(
        selectedRegion: region,
        numberOfDays: state.numberOfDays,
      ));

  void updateDays(int days) => emit(CustomTripState(
        selectedRegion: state.selectedRegion,
        numberOfDays: days.clamp(minDays, maxDays),
      ));

  /// What to ask the planner for, or null while no governorate is chosen.
  TripRequest? toRequest() {
    final region = state.selectedRegion ?? '';
    if (region.isEmpty) return null;
    return TripRequest(
      place: region,
      numberOfDays: state.numberOfDays,
      isCustom: true,
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_input.dart';

class TripInputNotifier extends Notifier<TripInput> {
  @override
  TripInput build() {
    return const TripInput();
  }

  void setDestination(String destination) {
    state = state.copyWith(destination: destination);
  }

  void setDays(int days) {
    state = state.copyWith(days: days);
  }

  void setBudget(double budget) {
    state = state.copyWith(budget: budget);
  }

  void setTravelType(String travelType) {
    state = state.copyWith(travelType: travelType);
  }

  void reset() {
    state = const TripInput();
  }
}

final tripInputProvider = NotifierProvider<TripInputNotifier, TripInput>(() {
  return TripInputNotifier();
});

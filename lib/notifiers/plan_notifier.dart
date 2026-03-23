import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_plan.dart';
import '../services/gemini_service.dart';
import 'trip_input_notifier.dart';

enum PlanStatus { idle, loading, success, error }

class PlanState {
  final PlanStatus status;
  final TripPlan? plan;
  final String? error;
  final String loadingMessage;
  final double progress;

  const PlanState({
    this.status = PlanStatus.idle,
    this.plan,
    this.error,
    this.loadingMessage = 'Crafting your journey...',
    this.progress = 0,
  });

  PlanState copyWith({
    PlanStatus? status,
    TripPlan? plan,
    String? error,
    String? loadingMessage,
    double? progress,
  }) {
    return PlanState(
      status: status ?? this.status,
      plan: plan ?? this.plan,
      error: error,
      loadingMessage: loadingMessage ?? this.loadingMessage,
      progress: progress ?? this.progress,
    );
  }
}

class PlanNotifier extends Notifier<PlanState> {
  late final GeminiService _geminiService;

  @override
  PlanState build() {
    _geminiService = GeminiService();
    return const PlanState();
  }

  Future<void> generatePlan() async {
    final input = ref.read(tripInputProvider);

    if (!input.isValid) {
      state = state.copyWith(
        status: PlanStatus.error,
        error: 'Please enter a destination',
      );
      return;
    }

    state = state.copyWith(
      status: PlanStatus.loading,
      loadingMessage: 'Analyzing destinations...',
      progress: 0.1,
      error: null,
    );

    // Simulate progress updates
    _updateProgress('Searching for the best deals...', 0.25);
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (state.status != PlanStatus.loading) return;
    _updateProgress('Optimizing your budget...', 0.45);
    await Future.delayed(const Duration(milliseconds: 600));
    
    if (state.status != PlanStatus.loading) return;
    _updateProgress('Crafting your itinerary...', 0.6);

    try {
      final planJson = await _geminiService.generateTripPlan(input);
      final plan = TripPlan.fromJson(planJson);

      if (state.status != PlanStatus.loading) return;
      _updateProgress('Finalizing your plan...', 0.9);
      await Future.delayed(const Duration(milliseconds: 400));

      state = state.copyWith(
        status: PlanStatus.success,
        plan: plan,
        progress: 1.0,
        loadingMessage: 'Your trip is ready!',
      );
    } catch (e) {
      state = state.copyWith(
        status: PlanStatus.error,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void _updateProgress(String message, double progress) {
    if (state.status == PlanStatus.loading) {
      state = state.copyWith(
        loadingMessage: message,
        progress: progress,
      );
    }
  }

  void reset() {
    state = const PlanState();
  }
}

final planProvider = NotifierProvider<PlanNotifier, PlanState>(() {
  return PlanNotifier();
});

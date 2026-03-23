class TripPlan {
  final String destination;
  final int days;
  final String travelType;
  final BudgetBreakdown budget;
  final List<DayItinerary> itinerary;
  final List<FoodRecommendation> foodRecommendations;
  final String heroImageQuery;

  const TripPlan({
    required this.destination,
    required this.days,
    required this.travelType,
    required this.budget,
    required this.itinerary,
    required this.foodRecommendations,
    this.heroImageQuery = '',
  });

  factory TripPlan.fromJson(Map<String, dynamic> json) {
    final budgetJson = json['budget'] as Map<String, dynamic>? ?? {};
    final itineraryJson = json['itinerary'] as List<dynamic>? ?? [];
    final foodJson = json['food_recommendations'] as List<dynamic>? ?? [];

    return TripPlan(
      destination: json['destination'] as String? ?? 'Unknown',
      days: json['days'] as int? ?? 1,
      travelType: json['travel_type'] as String? ?? 'Solo',
      budget: BudgetBreakdown.fromJson(budgetJson),
      itinerary: itineraryJson
          .map((e) => DayItinerary.fromJson(e as Map<String, dynamic>))
          .toList(),
      foodRecommendations: foodJson
          .map((e) => FoodRecommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      heroImageQuery: json['hero_image_query'] as String? ?? '',
    );
  }
}

class BudgetBreakdown {
  final double total;
  final double accommodation;
  final double travel;
  final double food;
  final double activities;
  final String currency;

  const BudgetBreakdown({
    required this.total,
    required this.accommodation,
    required this.travel,
    required this.food,
    this.activities = 0,
    this.currency = '₹',
  });

  factory BudgetBreakdown.fromJson(Map<String, dynamic> json) {
    return BudgetBreakdown(
      total: (json['total'] as num?)?.toDouble() ?? 0,
      accommodation: (json['accommodation'] as num?)?.toDouble() ?? 0,
      travel: (json['travel'] as num?)?.toDouble() ?? 0,
      food: (json['food'] as num?)?.toDouble() ?? 0,
      activities: (json['activities'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? '₹',
    );
  }

  double get accommodationPercent => total > 0 ? (accommodation / total * 100) : 0;
  double get travelPercent => total > 0 ? (travel / total * 100) : 0;
  double get foodPercent => total > 0 ? (food / total * 100) : 0;
  double get activitiesPercent => total > 0 ? (activities / total * 100) : 0;

  String formatAmount(double amount) {
    if (amount >= 100000) {
      return '$currency${(amount / 100000).toStringAsFixed(1)}L';
    }
    return '$currency${amount.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        )}';
  }
}

class DayItinerary {
  final int dayNumber;
  final String title;
  final String description;
  final List<ActivityChip> activities;

  const DayItinerary({
    required this.dayNumber,
    required this.title,
    required this.description,
    required this.activities,
  });

  factory DayItinerary.fromJson(Map<String, dynamic> json) {
    final activitiesJson = json['activities'] as List<dynamic>? ?? [];
    return DayItinerary(
      dayNumber: json['day_number'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      activities: activitiesJson
          .map((e) => ActivityChip.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ActivityChip {
  final String icon;
  final String label;

  const ActivityChip({required this.icon, required this.label});

  factory ActivityChip.fromJson(Map<String, dynamic> json) {
    return ActivityChip(
      icon: json['icon'] as String? ?? 'place',
      label: json['label'] as String? ?? '',
    );
  }
}

class FoodRecommendation {
  final String name;
  final String description;
  final String icon;

  const FoodRecommendation({
    required this.name,
    required this.description,
    this.icon = 'restaurant',
  });

  factory FoodRecommendation.fromJson(Map<String, dynamic> json) {
    return FoodRecommendation(
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? 'restaurant',
    );
  }
}

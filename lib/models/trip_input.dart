class TripInput {
  final String destination;
  final int days;
  final double budget;
  final String travelType;

  const TripInput({
    this.destination = '',
    this.days = 1,
    this.budget = 25000,
    this.travelType = 'Solo',
  });

  TripInput copyWith({
    String? destination,
    int? days,
    double? budget,
    String? travelType,
  }) {
    return TripInput(
      destination: destination ?? this.destination,
      days: days ?? this.days,
      budget: budget ?? this.budget,
      travelType: travelType ?? this.travelType,
    );
  }

  bool get isValid => destination.trim().isNotEmpty;

  String get budgetFormatted {
    if (budget >= 100000) {
      return '₹${(budget / 100000).toStringAsFixed(1)}L';
    }
    return '₹${budget.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        )}';
  }

  String get daysLabel => days >= 5 ? '5+ Days' : '$days ${days == 1 ? 'Day' : 'Days'}';
}

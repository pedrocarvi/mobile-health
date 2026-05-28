class HealthSummary {
  final double? steps;
  final double? calories;
  final double? sleepHours;
  final double? heartRate;
  final double? weight;
  final double? bloodOxygen;
  final String period;

  const HealthSummary({
    this.steps,
    this.calories,
    this.sleepHours,
    this.heartRate,
    this.weight,
    this.bloodOxygen,
    this.period = 'últimos 7 días',
  });

  Map<String, dynamic> toJson() => {
        if (steps != null) 'steps': steps,
        if (calories != null) 'calories': calories,
        if (sleepHours != null) 'sleep_hours': sleepHours,
        if (heartRate != null) 'heart_rate': heartRate,
        if (weight != null) 'weight': weight,
        if (bloodOxygen != null) 'blood_oxygen': bloodOxygen,
        'period': period,
      };
}

class Recommendation {
  final String category;
  final String message;
  final String priority;

  const Recommendation({
    required this.category,
    required this.message,
    required this.priority,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
        category: json['category'] as String,
        message: json['message'] as String,
        priority: json['priority'] as String,
      );
}

class AnalysisResult {
  final String summary;
  final List<Recommendation> recommendations;

  const AnalysisResult({required this.summary, required this.recommendations});

  factory AnalysisResult.fromJson(Map<String, dynamic> json) => AnalysisResult(
        summary: json['summary'] as String,
        recommendations: (json['recommendations'] as List)
            .map((e) => Recommendation.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

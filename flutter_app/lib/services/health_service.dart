import 'package:health/health.dart';
import '../models/health_data.dart';

class HealthService {
  static final _health = Health();

  static const _types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.HEART_RATE,
    HealthDataType.WEIGHT,
    HealthDataType.BLOOD_OXYGEN,
  ];

  static final _permissions = _types.map((_) => HealthDataAccess.READ).toList();

  Future<bool> requestPermissions() async {
    await _health.configure();
    return _health.requestAuthorization(_types, permissions: _permissions);
  }

  Future<HealthSummary> fetchLastWeekSummary() async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    final data = await _health.getHealthDataFromTypes(
      startTime: weekAgo,
      endTime: now,
      types: _types,
    );

    final deduped = _health.removeDuplicates(data);

    return HealthSummary(
      steps: _dailyAverage(deduped, HealthDataType.STEPS),
      calories: _dailyAverage(deduped, HealthDataType.ACTIVE_ENERGY_BURNED),
      sleepHours: _sleepAverage(deduped),
      heartRate: _simpleAverage(deduped, HealthDataType.HEART_RATE),
      weight: _lastValue(deduped, HealthDataType.WEIGHT),
      bloodOxygen: _simpleAverage(deduped, HealthDataType.BLOOD_OXYGEN),
    );
  }

  double? _dailyAverage(List<HealthDataPoint> data, HealthDataType type) {
    final points = data.where((p) => p.type == type).toList();
    if (points.isEmpty) return null;

    final byDay = <String, double>{};
    for (final p in points) {
      final day = '${p.dateFrom.year}-${p.dateFrom.month}-${p.dateFrom.day}';
      byDay[day] = (byDay[day] ?? 0) + (p.value as NumericHealthValue).numericValue.toDouble();
    }
    return byDay.values.reduce((a, b) => a + b) / byDay.length;
  }

  double? _sleepAverage(List<HealthDataPoint> data) {
    final points = data.where((p) => p.type == HealthDataType.SLEEP_ASLEEP).toList();
    if (points.isEmpty) return null;

    final byDay = <String, double>{};
    for (final p in points) {
      final day = '${p.dateFrom.year}-${p.dateFrom.month}-${p.dateFrom.day}';
      final minutes = p.dateTo.difference(p.dateFrom).inMinutes.toDouble();
      byDay[day] = (byDay[day] ?? 0) + minutes;
    }
    return byDay.values.reduce((a, b) => a + b) / byDay.length / 60;
  }

  double? _simpleAverage(List<HealthDataPoint> data, HealthDataType type) {
    final values = data
        .where((p) => p.type == type)
        .map((p) => (p.value as NumericHealthValue).numericValue.toDouble())
        .toList();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  double? _lastValue(List<HealthDataPoint> data, HealthDataType type) {
    final points = data.where((p) => p.type == type).toList()
      ..sort((a, b) => b.dateFrom.compareTo(a.dateFrom));
    if (points.isEmpty) return null;
    return (points.first.value as NumericHealthValue).numericValue.toDouble();
  }
}

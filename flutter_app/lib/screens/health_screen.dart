import 'package:flutter/material.dart';
import '../models/health_data.dart';

class HealthScreen extends StatelessWidget {
  final HealthSummary? summary;
  const HealthScreen({super.key, this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary == null) {
      return const Scaffold(
        body: Center(child: Text('Sin datos de salud disponibles')),
      );
    }

    final s = summary!;
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Datos de Salud')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (s.steps != null) _BarCard(
            title: 'Pasos diarios promedio',
            value: s.steps!,
            maxValue: 12000,
            unit: 'pasos',
            color: Colors.blue,
            goal: 10000,
            goalLabel: 'Meta: 10,000',
          ),
          if (s.sleepHours != null) _BarCard(
            title: 'Horas de sueño promedio',
            value: s.sleepHours!,
            maxValue: 12,
            unit: 'horas',
            color: Colors.indigo,
            goal: 8,
            goalLabel: 'Recomendado: 8h',
          ),
          if (s.heartRate != null) _GaugeCard(
            title: 'Frecuencia cardíaca en reposo',
            value: s.heartRate!,
            unit: 'bpm',
            min: 40,
            max: 120,
            normalMin: 60,
            normalMax: 100,
            color: Colors.red,
          ),
          if (s.calories != null) _BarCard(
            title: 'Calorías activas diarias',
            value: s.calories!,
            maxValue: 800,
            unit: 'kcal',
            color: Colors.orange,
            goal: 400,
            goalLabel: 'Meta: 400 kcal',
          ),
          if (s.weight != null) _InfoCard(
            title: 'Peso',
            value: '${s.weight!.toStringAsFixed(1)} kg',
            icon: Icons.monitor_weight,
            color: Colors.green,
          ),
          if (s.bloodOxygen != null) _GaugeCard(
            title: 'Saturación de oxígeno (SpO2)',
            value: s.bloodOxygen!,
            unit: '%',
            min: 90,
            max: 100,
            normalMin: 95,
            normalMax: 100,
            color: Colors.cyan,
          ),
        ],
      ),
    );
  }
}

class _BarCard extends StatelessWidget {
  final String title;
  final double value;
  final double maxValue;
  final String unit;
  final Color color;
  final double goal;
  final String goalLabel;

  const _BarCard({
    required this.title,
    required this.value,
    required this.maxValue,
    required this.unit,
    required this.color,
    required this.goal,
    required this.goalLabel,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maxValue).clamp(0.0, 1.0);
    final goalProgress = (goal / maxValue).clamp(0.0, 1.0);
    final isOnGoal = value >= goal;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${value.toStringAsFixed(value < 10 ? 1 : 0)} $unit',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Icon(
                  isOnGoal ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isOnGoal ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(goalLabel, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Stack(
              children: [
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                ),
                Positioned(
                  left: goalProgress * (MediaQuery.of(context).size.width - 64) - 1,
                  top: 0,
                  child: Container(width: 2, height: 10, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugeCard extends StatelessWidget {
  final String title;
  final double value;
  final String unit;
  final double min;
  final double max;
  final double normalMin;
  final double normalMax;
  final Color color;

  const _GaugeCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.normalMin,
    required this.normalMax,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isNormal = value >= normalMin && value <= normalMax;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withValues(alpha: 0.1),
              child: Text(
                value.toStringAsFixed(1),
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text('$unit  •  Normal: $normalMin–$normalMax $unit',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Chip(
              label: Text(isNormal ? 'Normal' : 'Revisar'),
              backgroundColor: isNormal ? Colors.green.shade50 : Colors.orange.shade50,
              labelStyle: TextStyle(
                color: isNormal ? Colors.green.shade700 : Colors.orange.shade700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

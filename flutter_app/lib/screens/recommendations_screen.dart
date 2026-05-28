import 'package:flutter/material.dart';
import '../models/health_data.dart';

class RecommendationsScreen extends StatelessWidget {
  final AnalysisResult? result;
  const RecommendationsScreen({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return const Scaffold(
        body: Center(child: Text('Sin recomendaciones disponibles')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Recomendaciones IA')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text('Resumen', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(result!.summary, style: const TextStyle(fontSize: 15, height: 1.4)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Recomendaciones personalizadas',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...result!.recommendations.map((r) => _RecommendationCard(rec: r)),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final Recommendation rec;
  const _RecommendationCard({required this.rec});

  static const _categoryConfig = {
    'actividad': (Icons.directions_run, Colors.blue),
    'sueño': (Icons.bedtime, Colors.indigo),
    'nutricion': (Icons.restaurant, Colors.green),
    'signos_vitales': (Icons.monitor_heart, Colors.red),
  };

  static const _priorityConfig = {
    'high': ('Alta', Colors.red),
    'medium': ('Media', Colors.orange),
    'low': ('Baja', Colors.green),
  };

  @override
  Widget build(BuildContext context) {
    final catConfig = _categoryConfig[rec.category] ??
        (Icons.tips_and_updates, Colors.grey);
    final prioConfig = _priorityConfig[rec.priority] ?? ('Baja', Colors.grey);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: catConfig.$2.withValues(alpha: 0.15),
              child: Icon(catConfig.$1, color: catConfig.$2, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        rec.category.replaceAll('_', ' ').toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: catConfig.$2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: prioConfig.$2.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          prioConfig.$1,
                          style: TextStyle(
                            fontSize: 11,
                            color: prioConfig.$2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(rec.message, style: const TextStyle(fontSize: 14, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/health_service.dart';
import '../services/api_service.dart';
import '../models/health_data.dart';
import 'health_screen.dart';
import 'recommendations_screen.dart';

class AppState extends ChangeNotifier {
  final _healthService = HealthService();
  final _apiService = ApiService();

  HealthSummary? healthSummary;
  AnalysisResult? analysisResult;
  bool isLoading = false;
  String? error;
  bool hasPermissions = false;

  Future<void> loadData() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      hasPermissions = await _healthService.requestPermissions();
      if (!hasPermissions) {
        error = 'No se otorgaron permisos de salud.';
        isLoading = false;
        notifyListeners();
        return;
      }

      healthSummary = await _healthService.fetchLastWeekSummary();
      analysisResult = await _apiService.analyze(healthSummary!);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final pages = [
      _DashboardPage(state: state),
      HealthScreen(summary: state.healthSummary),
      RecommendationsScreen(result: state.analysisResult),
    ];

    return Scaffold(
      body: state.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analizando tus datos de salud...'),
                ],
              ),
            )
          : state.error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(state.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: state.loadData,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.monitor_heart), label: 'Datos'),
          BottomNavigationBarItem(icon: Icon(Icons.tips_and_updates), label: 'IA'),
        ],
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  final AppState state;
  const _DashboardPage({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.healthSummary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Salud'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: state.loadData,
          ),
        ],
      ),
      body: s == null
          ? const Center(child: Text('Sin datos disponibles'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Resumen de los últimos 7 días',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _MetricCard(
                  icon: Icons.directions_walk,
                  label: 'Pasos diarios',
                  value: s.steps != null ? '${s.steps!.toStringAsFixed(0)} pasos' : '-',
                  color: Colors.blue,
                ),
                _MetricCard(
                  icon: Icons.local_fire_department,
                  label: 'Calorías activas',
                  value: s.calories != null ? '${s.calories!.toStringAsFixed(0)} kcal' : '-',
                  color: Colors.orange,
                ),
                _MetricCard(
                  icon: Icons.bedtime,
                  label: 'Horas de sueño',
                  value: s.sleepHours != null ? '${s.sleepHours!.toStringAsFixed(1)} h' : '-',
                  color: Colors.indigo,
                ),
                _MetricCard(
                  icon: Icons.favorite,
                  label: 'Frecuencia cardíaca',
                  value: s.heartRate != null ? '${s.heartRate!.toStringAsFixed(0)} bpm' : '-',
                  color: Colors.red,
                ),
                _MetricCard(
                  icon: Icons.monitor_weight,
                  label: 'Peso',
                  value: s.weight != null ? '${s.weight!.toStringAsFixed(1)} kg' : '-',
                  color: Colors.green,
                ),
                _MetricCard(
                  icon: Icons.air,
                  label: 'SpO2',
                  value: s.bloodOxygen != null ? '${s.bloodOxygen!.toStringAsFixed(1)}%' : '-',
                  color: Colors.cyan,
                ),
                if (state.analysisResult != null) ...[
                  const SizedBox(height: 20),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.tips_and_updates, color: Colors.blue),
                              const SizedBox(width: 8),
                              Text('Análisis IA',
                                  style: Theme.of(context).textTheme.titleSmall),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(state.analysisResult!.summary),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

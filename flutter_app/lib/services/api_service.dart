import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/health_data.dart';

class ApiService {
  // Cambiá esto por la IP de tu máquina en la red local cuando pruebes en dispositivo real.
  // Para simulador iOS, localhost funciona directamente.
  static const String _baseUrl = 'http://localhost:3000';

  Future<AnalysisResult> analyze(HealthSummary summary) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/analyze'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(summary.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Error del servidor: ${response.statusCode}');
    }

    return AnalysisResult.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}

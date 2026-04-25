import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ResultadoCaso {
  final String casoId;
  final String casoTitulo;
  final int correctas;
  final int total;
  final DateTime fecha;
  final int scorePES;

  ResultadoCaso({
    required this.casoId,
    required this.casoTitulo,
    required this.correctas,
    required this.total,
    required this.fecha,
    required this.scorePES,
  });

  Map<String, dynamic> toJson() => {
        'casoId': casoId,
        'casoTitulo': casoTitulo,
        'correctas': correctas,
        'total': total,
        'fecha': fecha.toIso8601String(),
        'scorePES': scorePES,
      };

  factory ResultadoCaso.fromJson(Map<String, dynamic> json) => ResultadoCaso(
        casoId: json['casoId'],
        casoTitulo: json['casoTitulo'],
        correctas: json['correctas'],
        total: json['total'],
        fecha: DateTime.parse(json['fecha']),
        scorePES: json['scorePES'],
      );

  double get porcentaje => total > 0 ? (correctas / total * 100) : 0;
}

class HistorialService {
  static const String _keyHistorial = 'historial_resultados';
  static const String _keyProgreso = 'progreso_general';

  Future<List<ResultadoCaso>> getHistorial() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyHistorial);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => ResultadoCaso.fromJson(json)).toList();
  }

  Future<void> guardarResultado(ResultadoCaso resultado) async {
    final prefs = await SharedPreferences.getInstance();
    final historial = await getHistorial();
    
    historial.add(resultado);
    
    final jsonString = jsonEncode(
      historial.map((r) => r.toJson()).toList(),
    );
    
    await prefs.setString(_keyHistorial, jsonString);
    await _actualizarProgreso(historial);
  }

  Future<void> _actualizarProgreso(List<ResultadoCaso> historial) async {
    if (historial.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    
    final casosCompletados = historial.map((r) => r.casoId).toSet().length;
    final promedioGeneral = historial.map((r) => r.porcentaje).reduce((a, b) => a + b) / historial.length;
    final mejorScore = historial.map((r) => r.porcentaje).reduce((a, b) => a > b ? a : b);

    final progreso = {
      'casosCompletados': casosCompletados,
      'intentosTotales': historial.length,
      'promedio': promedioGeneral,
      'mejorScore': mejorScore,
      'ultimoAcceso': DateTime.now().toIso8601String(),
    };

    await prefs.setString(_keyProgreso, jsonEncode(progreso));
  }

  Future<Map<String, dynamic>?> getProgreso() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyProgreso);
    if (jsonString == null) return null;
    return jsonDecode(jsonString);
  }

  Future<void> limpiarHistorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHistorial);
    await prefs.remove(_keyProgreso);
  }
}
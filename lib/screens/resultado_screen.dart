import 'package:flutter/material.dart';
import '../models/caso_clinico.dart';
import '../theme/app_theme.dart';
import 'pes_construction_screen.dart';

class ResultadoScreen extends StatelessWidget {
  final CasoClinico caso;
  final int correctas;
  final int total;

  const ResultadoScreen({
    super.key,
    required this.caso,
    required this.correctas,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (correctas / total * 100).round();
    final nota = percentage >= 70 ? 'Aprobado' : 'Revisar';
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: percentage >= 70
                    ? AppTheme.successGreen.withOpacity(0.15)
                    : AppTheme.warningYellow.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: percentage >= 70
                        ? AppTheme.successGreen
                        : AppTheme.warningYellow,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              nota,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: percentage >= 70
                    ? AppTheme.successGreen
                    : AppTheme.warningYellow,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$correctas de $total respuestas correctas',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Caso resuelto',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      caso.titulo,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Diagnóstico esperado',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      caso.diagnosticoEsperado.problema,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (caso.diagnosticoEsperado.etiologia != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'R/C ${caso.diagnosticoEsperado.etiologia}',
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Enseñanza clave',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      caso.ensenanzaClave,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PESConstructionScreen(),
                    ),
                  );
                },
                child: const Text('Armar diagnóstico PES'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Volver al inicio'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
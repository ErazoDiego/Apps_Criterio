import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/caso_clinico.dart';
import '../data/casos/caso_posoperatorio.dart';
import '../theme/app_theme.dart';
import '../services/historial_service.dart';

class PESConstructionScreen extends StatefulWidget {
  const PESConstructionScreen({super.key});

  @override
  State<PESConstructionScreen> createState() => _PESConstructionScreenState();
}

class _PESConstructionScreenState extends State<PESConstructionScreen> {
  late CasoClinico _caso;
  String? _selectedProblema;
  String? _selectedEtiologia;
  final Set<String> _selectedSigns = {};
  bool _submitted = false;
  int _score = 0;

  final List<String> _problemasOptions = [
    'Perfusión tisular ineficaz',
    'Dolor agudo',
    'Riesgo de infección',
    'Déficit de autocuidado',
    'Ansiedad',
  ];

  final List<String> _etiologiaOptions = [
    'Proceso infeccioso abdominal',
    'Técnica quirúrgica',
    'Ansiedad',
    'Inmovilidad',
  ];

  final List<String> _signosOptions = [
    'Hipotensión',
    'Taquicardia',
    'Oliguria',
    'Fiebre',
    'Abdomen distendido',
    'Herida seca sin cambios',
    'Dolor leve aislado',
  ];

  @override
  void initState() {
    super.initState();
    _caso = casoPosoperatorioComplicado();
  }

  void _toggleSelection(String section, String value) {
    if (_submitted) return;
    
    setState(() {
      if (section == 'problema') {
        _selectedProblema = _selectedProblema == value ? null : value;
      } else if (section == 'etiologia') {
        _selectedEtiologia = _selectedEtiologia == value ? null : value;
      } else if (section == 'signos') {
        if (_selectedSigns.contains(value)) {
          _selectedSigns.remove(value);
        } else {
          _selectedSigns.add(value);
        }
      }
    });
  }

  void _confirmarDiagnostico() {
    int score = 0;
    
    if (_selectedProblema == _caso.diagnosticoEsperado.problema) {
      score += 1;
    }
    if (_selectedEtiologia == _caso.diagnosticoEsperado.etiologia) {
      score += 1;
    }
    
    final correctoSigns = _caso.diagnosticoEsperado.signos.toSet();
    int signsCorrect = 0;
    for (var sign in _selectedSigns) {
      if (correctoSigns.contains(sign)) {
        signsCorrect++;
      }
    }
    
    if (signsCorrect >= 3) score += 1;
    if (score >= 2) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
    
    _guardarResultadoPES(score);
    
    setState(() {
      _score = score;
      _submitted = true;
    });
  }

  Future<void> _guardarResultadoPES(int scorePES) async {
    final historial = HistorialService();
    final resultadosAnteriores = await historial.getHistorial();
    
    ResultadoCaso? ultimo;
    if (resultadosAnteriores.isNotEmpty) {
      ultimo = resultadosAnteriores.last;
    }
    
    if (ultimo != null && ultimo.casoId == _caso.id) {
      final nuevosResultados = resultadosAnteriores.sublist(0, resultadosAnteriores.length - 1);
      final actualizado = ResultadoCaso(
        casoId: ultimo.casoId,
        casoTitulo: ultimo.casoTitulo,
        correctas: ultimo.correctas,
        total: ultimo.total,
        fecha: ultimo.fecha,
        scorePES: scorePES,
      );
      nuevosResultados.add(actualizado);
      
      for (var r in nuevosResultados) {
        await historial.guardarResultado(r);
      }
    } else {
      final resultado = ResultadoCaso(
        casoId: _caso.id,
        casoTitulo: _caso.titulo,
        correctas: 0,
        total: 3,
        fecha: DateTime.now(),
        scorePES: scorePES,
      );
      await historial.guardarResultado(resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Construí el diagnóstico'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildProblemaSection(),
            const SizedBox(height: 20),
            _buildEtiologiaSection(),
            const SizedBox(height: 20),
            _buildSignosSection(),
            const SizedBox(height: 24),
            _buildDiagnosticoArmado(),
            const SizedBox(height: 24),
            _buildFeedback(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.construction_rounded,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Construcción PES',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                Text(
                  'Armá el diagnóstico de enfermería arrastrando las opciones',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemaSection() {
    final isCorrect = _selectedProblema == _caso.diagnosticoEsperado.problema;
    final showResult = _submitted && isCorrect == false;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Problema (P)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'seleccioná uno',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _problemasOptions.map((p) {
            final isSelected = _selectedProblema == p;
            final expectedProblem = _caso.diagnosticoEsperado.problema;
            
            Color bgColor = Colors.white;
            Color borderColor = const Color(0xFFE5E7EB);
            
            if (isSelected) {
              bgColor = AppTheme.selectedBlue;
              borderColor = AppTheme.primaryBlue;
            }
            
            if (_submitted) {
              if (p == expectedProblem) {
                bgColor = const Color(0xFFDCFCE7);
                borderColor = AppTheme.successGreen;
              } else if (isSelected) {
                bgColor = const Color(0xFFFEE2E2);
                borderColor = AppTheme.errorRed;
              }
            }
            
            return GestureDetector(
              onTap: () => _toggleSelection('problema', p),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_submitted && p == expectedProblem)
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppTheme.successGreen,
                      ),
                    if (_submitted && isSelected && p != expectedProblem)
                      Icon(
                        Icons.cancel,
                        size: 16,
                        color: AppTheme.errorRed,
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        p,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEtiologiaSection() {
    final expectedEtiologia = _caso.diagnosticoEsperado.etiologia;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Etiología (E)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'seleccioná una',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _etiologiaOptions.map((e) {
            final isSelected = _selectedEtiologia == e;
            
            Color bgColor = Colors.white;
            Color borderColor = const Color(0xFFE5E7EB);
            
            if (isSelected) {
              bgColor = AppTheme.selectedBlue;
              borderColor = AppTheme.primaryBlue;
            }
            
            if (_submitted) {
              if (e == expectedEtiologia) {
                bgColor = const Color(0xFFDCFCE7);
                borderColor = AppTheme.successGreen;
              } else if (isSelected) {
                bgColor = const Color(0xFFFEE2E2);
                borderColor = AppTheme.errorRed;
              }
            }
            
            return GestureDetector(
              onTap: () => _toggleSelection('etiologia', e),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_submitted && e == expectedEtiologia)
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppTheme.successGreen,
                      ),
                    if (_submitted && isSelected && e != expectedEtiologia)
                      Icon(
                        Icons.cancel,
                        size: 16,
                        color: AppTheme.errorRed,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      e,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSignosSection() {
    final expectedSigns = _caso.diagnosticoEsperado.signos;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Signos y síntomas (S)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'seleccioná los correctos',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _signosOptions.map((s) {
            final isSelected = _selectedSigns.contains(s);
            final isExpected = expectedSigns.contains(s);
            
            Color bgColor = Colors.white;
            Color borderColor = const Color(0xFFE5E7EB);
            
            if (isSelected) {
              bgColor = AppTheme.selectedBlue;
              borderColor = AppTheme.primaryBlue;
            }
            
            if (_submitted) {
              if (isExpected) {
                bgColor = const Color(0xFFDCFCE7);
                borderColor = AppTheme.successGreen;
                if (!isSelected) {
                  bgColor = const Color(0xFFFDCFD6);
                  borderColor = AppTheme.warningYellow;
                }
              } else if (isSelected) {
                bgColor = const Color(0xFFFEE2E2);
                borderColor = AppTheme.errorRed;
              }
            }
            
            return GestureDetector(
              onTap: () => _toggleSelection('signos', s),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      size: 18,
                      color: isSelected || (_submitted && isExpected)
                          ? (_submitted
                              ? (isExpected
                                  ? AppTheme.successGreen
                                  : AppTheme.errorRed)
                              : AppTheme.primaryBlue)
                          : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDiagnosticoArmado() {
    if (_selectedProblema == null && _selectedEtiologia == null) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Diagnóstico armado',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          if (_selectedProblema != null) ...[
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 16),
                children: [
                  TextSpan(
                    text: _selectedProblema,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_selectedEtiologia != null) ...[
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 16),
                children: [
                  const TextSpan(text: 'R/C '),
                  TextSpan(
                    text: _selectedEtiologia,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_selectedSigns.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: _selectedSigns.map((s) {
                return Chip(
                  label: Text(
                    s,
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: AppTheme.selectedBlue,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedback() {
    if (!_submitted) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: (_selectedProblema != null &&
                  _selectedEtiologia != null &&
                  _selectedSigns.isNotEmpty)
              ? _confirmarDiagnostico
              : null,
          child: const Text('Confirmar diagnóstico'),
        ),
      );
    }
    
    final isGood = _score >= 2;
    
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isGood
                ? const Color(0xFFDCFCE7)
                : const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    isGood
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isGood
                        ? AppTheme.successGreen
                        : AppTheme.errorRed,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isGood ? '¡Muy bien!' : 'Revisá',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isGood
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_caso.diagnosticoEsperado.feedback != null)
                Text(
                  _caso.diagnosticoEsperado.feedback!,
                  style: const TextStyle(fontSize: 14),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Volver al inicio'),
          ),
        ),
      ],
    );
  }
}
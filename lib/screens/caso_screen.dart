import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/caso_clinico.dart';
import '../data/casos/caso_posoperatorio.dart';
import '../theme/app_theme.dart';
import '../services/historial_service.dart';
import 'resultado_screen.dart';

class CasoScreen extends StatefulWidget {
  const CasoScreen({super.key});

  @override
  State<CasoScreen> createState() => _CasoScreenState();
}

class _CasoScreenState extends State<CasoScreen> {
  late CasoClinico _caso;
  int _preguntaActual = 0;
  String? _respuestaSeleccionada;
  bool _mostrarFeedback = false;
  String? _selectedProblema;
  String? _selectedEtiologia;
  final Set<String> _selectedSigns = {};
  int _correctas = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _caso = casoPosoperatorioComplicado();
  }

  void _seleccionarOpcion(String opcionId) {
    if (_mostrarFeedback) return;
    setState(() {
      _respuestaSeleccionada = opcionId;
    });
  }

  void _confirmarRespuesta() {
    if (_respuestaSeleccionada == null) return;
    
    final pregunta = _caso.preguntas[_preguntaActual];
    final correcta = pregunta.opciones.firstWhere((o) => o.esCorrecta);
    final esCorrecta = _respuestaSeleccionada == correcta.id;
    
    if (esCorrecta) {
      _correctas++;
    }
    _total++;
    
    if (!esCorrecta) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    
    setState(() {
      _mostrarFeedback = true;
    });
  }

  void _siguientePregunta() {
    if (_preguntaActual < _caso.preguntas.length - 1) {
      setState(() {
        _preguntaActual++;
        _respuestaSeleccionada = null;
        _mostrarFeedback = false;
      });
    } else {
      _guardarResultado();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultadoScreen(
            caso: _caso,
            correctas: _correctas,
            total: _total,
          ),
        ),
      );
    }
  }

  Future<void> _guardarResultado() async {
    final historial = HistorialService();
    final resultado = ResultadoCaso(
      casoId: _caso.id,
      casoTitulo: _caso.titulo,
      correctas: _correctas,
      total: _total,
      fecha: DateTime.now(),
      scorePES: 0,
    );
    await historial.guardarResultado(resultado);
  }

  @override
  Widget build(BuildContext context) {
    final pregunta = _caso.preguntas[_preguntaActual];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_caso.titulo),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPacienteCard(),
            const SizedBox(height: 24),
            _buildPreguntaCard(pregunta),
            const SizedBox(height: 20),
            _buildOpciones(pregunta),
            const SizedBox(height: 24),
            _buildFeedback(pregunta),
          ],
        ),
      ),
    );
  }

  Widget _buildPacienteCard() {
    final p = _caso.paciente;
    final sv = p.signosVitales;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                  child: Icon(
                    p.genero == 'Femenino'
                        ? Icons.female_rounded
                        : Icons.male_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paciente',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${p.nombre}, ${p.edad} años',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.warningYellow.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _caso.nivel,
                    style: TextStyle(
                      color: AppTheme.warningYellow,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Posoperatorio de ${p.horasPostOp} horas de ${p.cirugia}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              p.evolucion,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Signos vitales',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _VitalChip(
                  icon: Icons.favorite_rounded,
                  label: 'FC',
                  value: '${sv.fc}',
                  isAlert: sv.fc! > 100,
                ),
                _VitalChip(
                  icon: Icons.speed_rounded,
                  label: 'TA',
                  value: '${sv.tas}/${sv.tad}',
                  isAlert: sv.tas! < 100,
                ),
                _VitalChip(
                  icon: Icons.thermostat_rounded,
                  label: 'Temp',
                  value: '${sv.temp}°C',
                  isAlert: sv.temp! > 38,
                ),
                _VitalChip(
                  icon: Icons.air_rounded,
                  label: 'FR',
                  value: '${sv.fr}',
                  isAlert: sv.fr! > 20,
                ),
                _VitalChip(
                  icon: Icons.water_drop_rounded,
                  label: 'Diuresis',
                  value: '${sv.diuresis} ml/h',
                  isAlert: true,
                ),
                if (p.lactate != null)
                  _VitalChip(
                    icon: Icons.science_rounded,
                    label: 'Lactato',
                    value: '${p.lactate}',
                    isAlert: p.lactate! > 2,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreguntaCard(Pregunta pregunta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            pregunta.paso,
            style: TextStyle(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          pregunta.pregunta,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildOpciones(Pregunta pregunta) {
    return Column(
      children: pregunta.opciones.map((opcion) {
        final isSelected = _respuestaSeleccionada == opcion.id;
        
        Color bgColor = Colors.white;
        Color borderColor = const Color(0xFFE5E7EB);
        
        if (isSelected) {
          bgColor = AppTheme.selectedBlue;
          borderColor = AppTheme.primaryBlue;
        }
        
        if (_mostrarFeedback && isSelected) {
          if (opcion.esCorrecta) {
            bgColor = const Color(0xFFDCFCE7);
            borderColor = AppTheme.successGreen;
          } else {
            bgColor = const Color(0xFFFEE2E2);
            borderColor = AppTheme.errorRed;
          }
        }
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _mostrarFeedback ? null : () => _seleccionarOpcion(opcion.id),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (_mostrarFeedback
                                ? (opcion.esCorrecta
                                    ? AppTheme.successGreen
                                    : AppTheme.errorRed)
                                : AppTheme.primaryBlue)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : const Color(0xFFE5E7EB),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          opcion.id,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opcion.texto,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (_mostrarFeedback && isSelected)
                      Icon(
                        opcion.esCorrecta
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: opcion.esCorrecta
                            ? AppTheme.successGreen
                            : AppTheme.errorRed,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeedback(Pregunta pregunta) {
    if (!_mostrarFeedback) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _respuestaSeleccionada != null ? _confirmarRespuesta : null,
          child: const Text('Confirmar respuesta'),
        ),
      );
    }
    
    final seleccionada = pregunta.opciones.firstWhere(
      (o) => o.id == _respuestaSeleccionada,
    );
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: seleccionada.esCorrecta
                ? const Color(0xFFDCFCE7)
                : const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    seleccionada.esCorrecta
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: seleccionada.esCorrecta
                        ? AppTheme.successGreen
                        : AppTheme.errorRed,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    seleccionada.esCorrecta ? 'Correcto' : 'Incorrecto',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: seleccionada.esCorrecta
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                seleccionada.justificacion ?? '',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _siguientePregunta,
            child: Text(
              _preguntaActual < _caso.preguntas.length - 1
                  ? 'Siguiente pregunta'
                  : 'Ver resultado',
            ),
          ),
        ),
      ],
    );
  }
}

class _VitalChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;

  const _VitalChip({
    required this.icon,
    required this.label,
    required this.value,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isAlert
            ? AppTheme.errorRed.withOpacity(0.1)
            : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isAlert ? AppTheme.errorRed : AppTheme.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isAlert ? AppTheme.errorRed : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
import '../../models/caso_clinico.dart';

CasoClinico casoPosoperatorioComplicado() {
  return CasoClinico(
    id: 'caso_001',
    titulo: 'Posoperatorio complicado',
    nivel: 'Avanzado',
    paciente: Paciente(
      nombre: 'María',
      genero: 'Femenino',
      edad: 68,
      cirugia: 'Hemicolectomía derecha',
      horasPostOp: 36,
      antecedentes: ['HTA', 'Diabetes tipo 2'],
      evolucion: 'Somnolienta, responde lento. Refiere dolor abdominal difuso.',
      estado: 'Paciente femenina de 68 años, posoperatorio de 36 horas de cirugía de colon (hemicolectomía derecha).',
      signosVitales: SignosVitales(
        fc: 118,
        tas: 90,
        tad: 55,
        fr: 26,
        temp: 38.7,
        satO2: 92,
        diuresis: 15,
      ),
      otrosDatos:
          'Diuresis: 15 ml/h en últimas 3 horas. Abdomen distendido, doloroso a la palpación. '
          'Herida quirúrgica sin sangrado evidente. Leve exudado seroso en apósito.',
      lactate: 3.5,
    ),
    preguntas: [
      Pregunta(
        paso: 'Análisis clínico',
        pregunta: '¿Cuál es la sospecha principal?',
        opciones: [
          Opcion(
            id: 'A',
            texto: 'Dolor posquirúrgico habitual',
            esCorrecta: false,
            justificacion:
                'Minimiza signos de gravedad. Los signos vitales alterados indican un cuadro más serio.',
          ),
          Opcion(
            id: 'B',
            texto: 'Shock hipovolémico por sangrado',
            esCorrecta: false,
            justificacion:
                'No hay evidencia clara de sangrado activo. La herida no sangra y el exudado es seroso.',
          ),
          Opcion(
            id: 'C',
            texto: 'Complicación infecciosa con posible sepsis',
            esCorrecta: true,
            justificacion:
                'Fiebre + taquicardia + hipotensión → respuesta inflamatoria sistémica. '
                'Oliguria + lactato elevado → hipoperfusión. Abdomen distendido → posible foco abdominal.',
          ),
          Opcion(
            id: 'D',
            texto: 'Ansiedad posoperatoria',
            esCorrecta: false,
            justificacion:
                'Diagnóstico peligroso si se subestima el cuadro. Los signos físicos son demasiado severos.',
          ),
        ],
      ),
      Pregunta(
        paso: 'Priorización',
        pregunta: '¿Cuál es la intervención PRIORITARIA?',
        opciones: [
          Opcion(
            id: 'A',
            texto: 'Administrar analgésicos',
            esCorrecta: false,
            justificacion:
                'Puede enmascarar la evolución del cuadro séptico. No es prioridad en este momento.',
          ),
          Opcion(
            id: 'B',
            texto: 'Iniciar antibióticos sin indicación',
            esCorrecta: false,
            justificacion:
                'Fuera de protocolo sin indicación médica. El antibiótico debe ser prescripto por el médico.',
          ),
          Opcion(
            id: 'C',
            texto:
                'Notificar al equipo médico + iniciar monitorización estricta + preparar fluidos',
            esCorrecta: true,
            justificacion:
                'El paciente presenta criterios de sepsis con compromiso hemodinámico. '
                'Prioridades: reconocimiento précoce, soporte hemodinámico, activación del equipo.',
          ),
          Opcion(
            id: 'D',
            texto: 'Retirar el apósito',
            esCorrecta: false,
            justificacion:
                'Irrelevante en esta fase. Hay intervenciones de mayor prioridad.',
          ),
        ],
      ),
    ],
    diagnosticoEsperado: DiagnosticoPES(
      problema: 'Perfusión tisular ineficaz',
      etiologia: 'Proceso infeccioso abdominal',
      signos: ['Hipotensión', 'Taquicardia', 'Oliguria', 'Fiebre', 'Abdomen distendido'],
      esCorrecto: true,
      feedback:
          'Identificaste un compromiso sistémico con alteración de la perfusión asociado a un proceso infeccioso. '
          'Priorizaste correctamente signos de hipoperfusión (oliguria, lactato elevado) por sobre manifestaciones locales.',
    ),
    ensenanzaClave:
        'Este caso entrena algo crítico: no todo posoperatorio con dolor es "normal". '
        'Hay que integrar los signos clínicos — no analizarlos de forma aislada. '
        'El error más grave es subestimar un cuadro séptico.',
    temas: ['Sepsis', 'Posoperatorio', 'Priorización', 'Shock', 'Perfusión'],
  );
}
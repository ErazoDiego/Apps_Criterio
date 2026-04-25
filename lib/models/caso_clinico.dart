class SignosVitales {
  final int? fc;
  final int? tas;
  final int? tad;
  final int? fr;
  final double? temp;
  final int? satO2;
  final int? diuresis;

  const SignosVitales({
    this.fc,
    this.tas,
    this.tad,
    this.fr,
    this.temp,
    this.satO2,
    this.diuresis,
  });
}

class Paciente {
  final String nombre;
  final String genero;
  final int edad;
  final String cirugia;
  final int horasPostOp;
  final List<String> antecedentes;
  final String evolucion;
  final String estado;
  final SignosVitales signosVitales;
  final String otrosDatos;
  final double? lactate;

  const Paciente({
    required this.nombre,
    required this.genero,
    required this.edad,
    required this.cirugia,
    required this.horasPostOp,
    required this.antecedentes,
    required this.evolucion,
    required this.estado,
    required this.signosVitales,
    required this.otrosDatos,
    this.lactate,
  });
}

class Opcion {
  final String id;
  final String texto;
  final bool esCorrecta;
  final String? justificacion;

  const Opcion({
    required this.id,
    required this.texto,
    required this.esCorrecta,
    this.justificacion,
  });
}

class Pregunta {
  final String paso;
  final String pregunta;
  final List<Opcion> opciones;
  final String? explicacionExtra;

  const Pregunta({
    required this.paso,
    required this.pregunta,
    required this.opciones,
    this.explicacionExtra,
  });
}

class DiagnosticoPES {
  final String problema;
  final String? etiologia;
  final List<String> signos;
  final bool esCorrecto;
  final String? feedback;

  const DiagnosticoPES({
    required this.problema,
    this.etiologia,
    required this.signos,
    required this.esCorrecto,
    this.feedback,
  });
}

class CasoClinico {
  final String id;
  final String titulo;
  final String nivel;
  final Paciente paciente;
  final List<Pregunta> preguntas;
  final DiagnosticoPES diagnosticoEsperado;
  final String ensenanzaClave;
  final List<String> temas;

  const CasoClinico({
    required this.id,
    required this.titulo,
    required this.nivel,
    required this.paciente,
    required this.preguntas,
    required this.diagnosticoEsperado,
    required this.ensenanzaClave,
    required this.temas,
  });
}
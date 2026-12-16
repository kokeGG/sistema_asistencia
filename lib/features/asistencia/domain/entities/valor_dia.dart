/// Valores de la columna "Asistencia" en el orden en que rotan con doble
/// toque: A (asistencia) → F (falta) → I (incapacidad) → V (vacaciones)
/// → D (descanso) → A.
const valoresDia = ['A', 'F', 'I', 'V', 'D'];

/// Siguiente valor del día; sin valor (o uno desconocido) empieza en "A".
String siguienteValorDia(String? actual) {
  final i = valoresDia.indexOf(actual ?? '');
  return i == -1 ? 'A' : valoresDia[(i + 1) % valoresDia.length];
}

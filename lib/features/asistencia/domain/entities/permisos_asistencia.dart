/// Permisos del usuario en el módulo de asistencia (M_ASISTENCIA), tomados
/// de los permisos de su rol en la empresa seleccionada.
class PermisosAsistencia {
  static const tagRegistrar = 'M_ASISTENCIA_REGISTRAR_DIARIA';
  static const tagEditarHora = 'M_ASISTENCIA_EDITAR_HORA_ASISTENCIA';
  static const tagCentroCosto = 'M_ASISTENCIA_CAMBIAR_CENTRO_COSTO';
  static const tagAutorizar = 'M_ASISTENCIA_AUTORIZAR';
  static const tagEnviarNomina = 'M_ASISTENCIA_ENVIAR_NOMINA';

  final Set<String> tags;

  const PermisosAsistencia(this.tags);

  static const ninguno = PermisosAsistencia({});

  /// Registrar asistencia, salida, foto, descanso y sincronizar.
  bool get registrar => tags.contains(tagRegistrar);
  bool get editarHora => tags.contains(tagEditarHora);
  bool get moverCentroCosto => tags.contains(tagCentroCosto);
  bool get autorizar => tags.contains(tagAutorizar);
  bool get enviarNomina => tags.contains(tagEnviarNomina);
}

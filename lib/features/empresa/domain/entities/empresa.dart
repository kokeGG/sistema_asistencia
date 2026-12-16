class Empresa {
  final int id;
  final String razonSocial;
  final String nombreComercial;
  final String rfc;

  /// Id del corporativo de la empresa (se usa al aplicar incidencias).
  final int? corporativoId;

  /// Logo en base64 (PNG), tal como lo manda el API en `logoByte`.
  final String? logoBase64;

  const Empresa({
    required this.id,
    required this.razonSocial,
    required this.nombreComercial,
    required this.rfc,
    this.corporativoId,
    this.logoBase64,
  });
}

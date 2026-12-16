import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../shared/infrastructure/api/api_dio.dart';
import '../../domain/domain.dart';
import '../../../auth/infrastructure/errors/auth_errors.dart';
import '../mappers/asistencia_empleado_mapper.dart';
import '../mappers/asistencia_escritura_mapper.dart';
import '../mappers/nomina_mapper.dart';
import '../mappers/permisos_mapper.dart';

class AsistenciaDataSourceImpl extends AsistenciaDataSource {
  static final _apiDate = DateFormat("yyyy-MM-dd'T'HH:mm:ss");

  final Dio dio;

  AsistenciaDataSourceImpl({required String accessToken})
    : dio = buildApiDio(accessToken: accessToken);

  @override
  Future<List<Nomina>> getNominasAbiertas(int idEmpresa) async {
    try {
      final response = await dio.get('/Nomina/Open/$idEmpresa');
      return NominaMapper.fromJsonList(response.data);
    } catch (e) {
      throw mapApiError(e, fallback: 'No fue posible cargar las nóminas');
    }
  }

  @override
  Future<List<AsistenciaEmpleado>> getAsistencias({
    required int idEmpresa,
    required Nomina nomina,
    required DateTime fechaRegistro,
  }) async {
    try {
      final response = await dio.get(
        '/AsistenciaEmpleado/Empresa/$idEmpresa',
        queryParameters: {
          'fechaInicio': _apiDate.format(nomina.fechaInicio),
          'fechaFin': _apiDate.format(nomina.fechaFin),
          'nominaId': nomina.id,
          'fechaRegistro': _apiDate.format(fechaRegistro),
        },
      );
      return AsistenciaEmpleadoMapper.fromJsonList(response.data);
    } catch (e) {
      throw mapApiError(e, fallback: 'No fue posible cargar la asistencia');
    }
  }

  @override
  Future<void> registrarAsistencia({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String valorDia,
  }) => _escribir(
    () => dio.post(
      '/AsistenciaEmpleado',
      data: AsistenciaEscrituraMapper.registro(
        empleado,
        nomina: nomina,
        fecha: fecha,
        valorDia: valorDia,
      ),
    ),
    fallback: 'No fue posible registrar la asistencia',
  );

  @override
  Future<void> guardarFoto({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String fotoBase64,
    required String comentario,
  }) => _escribir(
    () => dio.post(
      '/AsistenciaEmpleado/PostFoto',
      data: AsistenciaEscrituraMapper.foto(
        empleado,
        nomina: nomina,
        fecha: fecha,
        fotoBase64: fotoBase64,
        comentario: comentario,
      ),
    ),
    fallback: 'No fue posible guardar la foto',
  );

  @override
  Future<void> editarHora({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required DateTime hora,
  }) => _escribir(
    () => dio.put(
      '/AsistenciaEmpleado/EditarHora',
      data: AsistenciaEscrituraMapper.hora(
        empleado,
        nomina: nomina,
        fecha: fecha,
        hora: hora,
      ),
    ),
    fallback: 'No fue posible cambiar la hora',
  );

  @override
  Future<void> registrarSalida({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
  }) => _escribir(
    () => dio.post(
      '/AsistenciaEmpleado/PostSalida',
      data: AsistenciaEscrituraMapper.salida(
        empleado,
        nomina: nomina,
        fecha: fecha,
      ),
    ),
    fallback: 'No fue posible registrar la salida',
  );

  @override
  Future<List<Sucursal>> getSucursales(int idEmpresa) async {
    try {
      final response = await dio.get(
        '/Sucursales/Empresa',
        queryParameters: {'idEmpresa': idEmpresa},
      );
      final data = response.data;
      if (data is! List) return [];
      return data
          .whereType<Map>()
          .map(
            (j) => Sucursal(
              id: j['id'] as int? ?? 0,
              nombre: (j['nombre'] ?? '').toString().trim(),
            ),
          )
          .where((s) => s.id != 0)
          .toList();
    } catch (e) {
      throw mapApiError(
        e,
        fallback: 'No fue posible cargar los centros de costo',
      );
    }
  }

  @override
  Future<void> cambiarCentroCosto({
    required int idUsuario,
    required AsistenciaEmpleado empleado,
    required int sucursalId,
  }) async {
    const fallback = 'No fue posible cambiar el centro de costo';
    Map<String, dynamic> contrato;
    try {
      final response = await dio.get('/Contratos/${empleado.contratoId}');
      if (response.data is! Map) throw CustomError(fallback);
      contrato = Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      throw mapApiError(e, fallback: fallback);
    }
    await _escribir(
      () => dio.put(
        '/AsistenciaEmpleado/ActualizarCentroCosto/$idUsuario'
        '/AsistenciaId/${empleado.asistenciaId}',
        data: AsistenciaEscrituraMapper.contratoConSucursal(
          contrato,
          sucursalId,
        ),
      ),
      fallback: fallback,
    );
  }

  @override
  Future<void> autorizar(List<int> asistenciaIds) => _escribir(
    () => dio.put(
      '/AsistenciaEmpleado/ActualizarAutorizacion',
      data: asistenciaIds,
    ),
    fallback: 'No fue posible autorizar la asistencia',
  );

  @override
  Future<void> aplicarDescanso({
    required List<AsistenciaEmpleado> empleados,
    required Nomina nomina,
    required DateTime fecha,
  }) => _escribir(
    () => dio.post(
      '/AsistenciaEmpleado/Descanso',
      data: AsistenciaEscrituraMapper.descansos(
        empleados,
        nomina: nomina,
        fecha: fecha,
      ),
    ),
    fallback: 'No fue posible aplicar el descanso',
  );

  @override
  Future<void> sincronizar(DateTime fecha) => _escribir(
    () => dio.post(
      '/AsistenciaEmpleado/SincronizarAsistenciaDiaria',
      data:
          '"${_apiDate.format(DateTime(fecha.year, fecha.month, fecha.day))}"',
      options: Options(contentType: Headers.jsonContentType),
    ),
    fallback: 'No fue posible sincronizar la asistencia',
  );

  @override
  Future<int> enviarIncidencias({
    required int idUsuario,
    required int corporativoId,
    required int idEmpresa,
    required Nomina nomina,
  }) async {
    const fallback = 'No fue posible enviar las incidencias';
    List<Map<String, dynamic>> incidencias;
    try {
      final response = await dio.get(
        '/AsistenciaEmpleado/Empresa/Auditable/$idEmpresa',
        queryParameters: {
          'fechaInicio': _apiDate.format(nomina.fechaInicio),
          'fechaFin': _apiDate.format(nomina.fechaFin),
          'nominaId': nomina.id,
        },
      );
      incidencias = AsistenciaEscrituraMapper.incidencias(
        AsistenciaEmpleadoMapper.fromJsonList(response.data),
      );
    } catch (e) {
      throw mapApiError(e, fallback: fallback);
    }
    if (incidencias.isEmpty) {
      throw CustomError(
        'No hay incidencias autorizadas pendientes de enviar '
        'en el periodo de la nómina.',
      );
    }
    await _escribir(
      () => dio.put(
        '/AsistenciaEmpleado/Nomina/ActualizarIncidencias/$idUsuario'
        '/Corporativo/$corporativoId/${nomina.id}',
        data: incidencias,
      ),
      fallback: fallback,
    );
    return incidencias.length;
  }

  @override
  Future<PermisosAsistencia> getPermisos({
    required int idUsuario,
    required int idEmpresa,
  }) async {
    try {
      final roles = PermisosMapper.rolesDeEmpresa(
        (await dio.get('/Usuarios/$idUsuario/Roles')).data,
        idEmpresa,
      );
      final tags = <String>{};
      for (final rol in roles) {
        tags.addAll(
          PermisosMapper.tags((await dio.get('/Roles/$rol/Permisos')).data),
        );
      }
      return PermisosAsistencia(tags);
    } on DioException catch (e) {
      // Un 403 aquí puede ser solo falta de acceso a los catálogos de
      // seguridad, no sesión vencida: solo 401 manda al login.
      if (e.response?.statusCode == 401) throw SessionExpired();
      throw CustomError('No fue posible cargar tus permisos');
    } catch (e) {
      throw mapApiError(e, fallback: 'No fue posible cargar tus permisos');
    }
  }

  /// Ejecuta una escritura y revisa la respuesta: la web toma como error un
  /// resultado `<= 0` o un `Status`/`IsSuccess` en false.
  Future<void> _escribir(
    Future<Response> Function() request, {
    required String fallback,
  }) async {
    try {
      final data = (await request()).data;
      if (data is num && data <= 0) throw CustomError(fallback);
      if (data is Map) {
        final ok =
            data['Status'] ??
            data['status'] ??
            data['IsSuccess'] ??
            data['isSuccess'];
        if (ok == false) {
          final message = data['Mensaje'] ?? data['Message'] ?? data['message'];
          throw CustomError(
            message is String && message.isNotEmpty ? message : fallback,
          );
        }
      }
    } catch (e) {
      throw mapApiError(e, fallback: fallback);
    }
  }
}

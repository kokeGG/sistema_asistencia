# API Nómina-Conciliación: referencia de endpoints

> Generado a partir de la Help Page de ASP.NET Web API (`https://apidemorrhhconsultoria.addcontrol-desarrollos.com/Help`) el 2026-12-15. El servidor no trae descripción para ningún endpoint: esta referencia recoge rutas, parámetros y modelos tal como los publica la Help Page. Las secciones 1, 2 y 5 son notas nuestras, tomadas del código de la app.

Descripción del servidor: *API de las tablas de la DB de ODIN*

## Contenido

1. [Información general](#informacion-general)
2. [Endpoints que ya usa la app](#endpoints-que-ya-usa-la-app)
3. [Endpoints por área](#endpoints-por-area)
   - [Autenticación y seguridad](#area-autenticaci-n-y-seguridad) (39)
   - [Asistencia y biométricos](#area-asistencia-y-biom-tricos) (36)
   - [Empleados](#area-empleados) (47)
   - [Empresas y organización](#area-empresas-y-organizaci-n) (79)
   - [Contratos](#area-contratos) (25)
   - [Nómina](#area-n-mina) (134)
   - [Finiquitos, formatos y conceptos](#area-finiquitos-formatos-y-conceptos) (46)
   - [CFDI y SAT](#area-cfdi-y-sat) (29)
   - [Tarifas y tablas de cálculo](#area-tarifas-y-tablas-de-c-lculo) (60)
   - [Catálogos](#area-cat-logos) (126)
4. [Modelos (DTO y enums)](#modelos)
5. [Observaciones y riesgos](#observaciones)

<a id="informacion-general"></a>
## 1. Información general

| | |
|---|---|
| URL base | `https://apidemorrhhconsultoria.addcontrol-desarrollos.com` (en la app: clave `API_URL` del `.env`) |
| Tecnología | ASP.NET Web API (.NET Framework), Help Page en `/Help` |
| Total | **621 endpoints** en **113 controladores**: 450 GET, 83 POST, 62 PUT, 26 DELETE |
| Formatos | `application/json` y `application/xml` (la app usa JSON) |

### Autenticación

1. `POST /Auth` con body `{ "email": "...", "pass": "..." }`.
2. La respuesta trae `token` y `usuario`. Así lo lee la app en `AuthDataSourceImpl`; la Help Page no documenta la respuesta.
3. El resto de las llamadas envían el encabezado `Authorization: Bearer <token>` (ver `buildApiDio`).
4. Si la API responde 401 o 403, la app manda al usuario de vuelta al login (`mapApiError` lo convierte en `SessionExpired`).

### Convenciones

- **Rutas sin prefijo `/api`**: van directo sobre la URL base, por ejemplo `GET {API_URL}/Nomina/Open/5`.
- **Mayúsculas y minúsculas**: el ruteo de ASP.NET no las distingue (`BuzonCFDI` = `BuzonCfdi`).
- **Nombres de propiedades**: los modelos se documentan en PascalCase (`EmpleadoId`), pero el JSON de ejemplo de la API usa camelCase (`empleadoId`). La app envía camelCase.
- **Paginación**: `.../Paged?Start=&Limit=&Search=`, a veces con filtros extra (`EmpresaId`, `EstatusId`, ...).
- **Búsquedas**: `X?codigo=`, `X?nombre=`, `X/Clave?clave=`, `X/{id}`, `X/Empresa/{id}`.
- **Fechas**: tipo `date` de .NET (`DateTime`). La app envía `yyyy-MM-ddTHH:mm:ss` sin zona horaria.
- **Respuestas**: 618 de 621 devuelven `IHttpActionResult` sin esquema publicado. Para saber la forma real hay que llamar al endpoint. En escrituras, la web trata como error un resultado `<= 0` o un objeto con `Status`/`IsSuccess` en `false` (la app replica esa regla en `_escribir`).
- **Parámetros de ruta**: todos son obligatorios. Los de query aparecen como *Required* cuando la Help Page lo indica.

<a id="endpoints-que-ya-usa-la-app"></a>
## 2. Endpoints que ya usa la app

| Endpoint | Dónde |
|---|---|
| [`GET AsistenciaEmpleado/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}&fechaRegistro={fechaRegistro}`](#ep-get-asistenciaempleado-empresa-empresa) | `AsistenciaDataSourceImpl.getAsistencias` |
| [`POST AsistenciaEmpleado/PostFoto`](#ep-post-asistenciaempleado-postfoto) | `AsistenciaDataSourceImpl.guardarFoto` |
| [`POST AsistenciaEmpleado`](#ep-post-asistenciaempleado) | `AsistenciaDataSourceImpl.registrarAsistencia` |
| [`PUT AsistenciaEmpleado/EditarHora`](#ep-put-asistenciaempleado-editarhora) | `AsistenciaDataSourceImpl.editarHora` |
| [`POST Auth`](#ep-post-auth) | Login (`AuthDataSourceImpl.login`) |
| [`GET Nomina/Open/{idEmpresa}`](#ep-get-nomina-open-idempresa) | `AsistenciaDataSourceImpl.getNominasAbiertas` |

<a id="endpoints-por-area"></a>
## 3. Endpoints por área

Cada controlador empieza con una tabla resumen; debajo va el detalle de cada endpoint. ✅ = ya lo usa la app.

<a id="area-autenticaci-n-y-seguridad"></a>
### Autenticación y seguridad

Controladores: [Auth](#ctrl-auth), [CustomHelp](#ctrl-customhelp), [Log](#ctrl-log), [Modulos](#ctrl-modulos), [Roles](#ctrl-roles), [RolesPermisos](#ctrl-rolespermisos), [Usuarios](#ctrl-usuarios)

<a id="ctrl-auth"></a>
#### Auth

| Método | Ruta | Body |
|---|---|---|
| `POST` | [`Auth`](#ep-post-auth) ✅ | [CredencialesDto](#modelo-credencialesdto) |

<a id="ep-post-auth"></a>
##### `POST /Auth` ✅

Lo usa la app: Login (`AuthDataSourceImpl.login`).

**Body:** [CredencialesDto](#modelo-credencialesdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-customhelp"></a>
#### CustomHelp

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`CustomHelp/CryptoPass?pass={pass}`](#ep-get-customhelp-cryptopass) |  |

<a id="ep-get-customhelp-cryptopass"></a>
##### `GET /CustomHelp/CryptoPass?pass={pass}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `pass` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-log"></a>
#### Log

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Log/Usuario/{id}`](#ep-get-log-usuario-id) |  |
| `GET` | [`Log`](#ep-get-log) |  |
| `GET` | [`Log/{id}`](#ep-get-log-id) |  |
| `POST` | [`Log`](#ep-post-log) | [LogEscrituraDto](#modelo-logescrituradto) |

<a id="ep-get-log-usuario-id"></a>
##### `GET /Log/Usuario/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-log"></a>
##### `GET /Log`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-log-id"></a>
##### `GET /Log/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-log"></a>
##### `POST /Log`

**Body:** [LogEscrituraDto](#modelo-logescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-modulos"></a>
#### Modulos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Modulos/Sistema/{idSistema}`](#ep-get-modulos-sistema-idsistema) |  |
| `GET` | [`Modulos/Rol/{id}`](#ep-get-modulos-rol-id) |  |
| `GET` | [`Modulos/Rol/{id}/Sistema/{idSistema}`](#ep-get-modulos-rol-id-sistema-idsistema) |  |
| `GET` | [`Modulos/Acciones`](#ep-get-modulos-acciones) |  |
| `GET` | [`Modulos/Acciones/{id}`](#ep-get-modulos-acciones-id) |  |
| `GET` | [`Modulos/Acciones/{tag}`](#ep-get-modulos-acciones-tag) |  |
| `GET` | [`Modulos/{id}/Acciones`](#ep-get-modulos-id-acciones) |  |
| `GET` | [`Modulos`](#ep-get-modulos) |  |
| `GET` | [`Modulos/{id}`](#ep-get-modulos-id) |  |

<a id="ep-get-modulos-sistema-idsistema"></a>
##### `GET /Modulos/Sistema/{idSistema}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idSistema` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-rol-id"></a>
##### `GET /Modulos/Rol/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-rol-id-sistema-idsistema"></a>
##### `GET /Modulos/Rol/{id}/Sistema/{idSistema}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `idSistema` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-acciones"></a>
##### `GET /Modulos/Acciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-acciones-id"></a>
##### `GET /Modulos/Acciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-acciones-tag"></a>
##### `GET /Modulos/Acciones/{tag}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `tag` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-id-acciones"></a>
##### `GET /Modulos/{id}/Acciones`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos"></a>
##### `GET /Modulos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-modulos-id"></a>
##### `GET /Modulos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-roles"></a>
#### Roles

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Roles/{id}`](#ep-delete-roles-id) |  |
| `GET` | [`Roles`](#ep-get-roles) |  |
| `GET` | [`Roles/{id}`](#ep-get-roles-id) |  |
| `GET` | [`Roles?nombre={nombre}`](#ep-get-roles-2) |  |
| `GET` | [`Roles?idEmpresa={idEmpresa}`](#ep-get-roles-3) |  |
| `POST` | [`Roles`](#ep-post-roles) | [RolEscrituraDto](#modelo-rolescrituradto) |
| `PUT` | [`Roles/{id}`](#ep-put-roles-id) | [RolEscrituraDto](#modelo-rolescrituradto) |

<a id="ep-delete-roles-id"></a>
##### `DELETE /Roles/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-roles"></a>
##### `GET /Roles`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-roles-id"></a>
##### `GET /Roles/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-roles-2"></a>
##### `GET /Roles?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-roles-3"></a>
##### `GET /Roles?idEmpresa={idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-roles"></a>
##### `POST /Roles`

**Body:** [RolEscrituraDto](#modelo-rolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-roles-id"></a>
##### `PUT /Roles/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [RolEscrituraDto](#modelo-rolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-rolespermisos"></a>
#### RolesPermisos

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Roles/{id}/Permisos`](#ep-delete-roles-id-permisos) |  |
| `DELETE` | [`Roles/{id}/Permisos/{sistema}`](#ep-delete-roles-id-permisos-sistema) |  |
| `GET` | [`Roles/{id}/Permisos`](#ep-get-roles-id-permisos) |  |
| `POST` | [`Roles/{id}/Permisos`](#ep-post-roles-id-permisos) | Collection of [RolPermisoEscrituraDto](#modelo-rolpermisoescrituradto) |

<a id="ep-delete-roles-id-permisos"></a>
##### `DELETE /Roles/{id}/Permisos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-delete-roles-id-permisos-sistema"></a>
##### `DELETE /Roles/{id}/Permisos/{sistema}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `sistema` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-roles-id-permisos"></a>
##### `GET /Roles/{id}/Permisos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-roles-id-permisos"></a>
##### `POST /Roles/{id}/Permisos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** Collection of [RolPermisoEscrituraDto](#modelo-rolpermisoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-usuarios"></a>
#### Usuarios

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Usuarios/Rol/{id}`](#ep-delete-usuarios-rol-id) |  |
| `DELETE` | [`Usuarios/{idUsuario}/Sucursales?idEmpresa={idEmpresa}`](#ep-delete-usuarios-idusuario-sucursales) |  |
| `DELETE` | [`Usuarios/{id}`](#ep-delete-usuarios-id) |  |
| `GET` | [`Usuarios/Paged?CorporativoId={CorporativoId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-usuarios-paged) |  |
| `GET` | [`Usuarios/{id}/Roles`](#ep-get-usuarios-id-roles) |  |
| `GET` | [`Usuarios/{id}/Sucursales`](#ep-get-usuarios-id-sucursales) |  |
| `GET` | [`Usuarios`](#ep-get-usuarios) |  |
| `GET` | [`Usuarios/{id}`](#ep-get-usuarios-id) |  |
| `GET` | [`Usuarios?email={email}`](#ep-get-usuarios-2) |  |
| `POST` | [`Usuarios/Rol`](#ep-post-usuarios-rol) | [UsuarioRolEscrituraDto](#modelo-usuariorolescrituradto) |
| `POST` | [`Usuarios/Sucursales`](#ep-post-usuarios-sucursales) | Collection of [UsuarioSucursalEscrituraDto](#modelo-usuariosucursalescrituradto) |
| `POST` | [`Usuarios`](#ep-post-usuarios) | [UsuarioEscrituraDto](#modelo-usuarioescrituradto) |
| `PUT` | [`Usuarios/{id}`](#ep-put-usuarios-id) | [UsuarioEscrituraDto](#modelo-usuarioescrituradto) |

<a id="ep-delete-usuarios-rol-id"></a>
##### `DELETE /Usuarios/Rol/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-delete-usuarios-idusuario-sucursales"></a>
##### `DELETE /Usuarios/{idUsuario}/Sucursales?idEmpresa={idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idUsuario` | ruta | integer | Sí |  |
| `idEmpresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-delete-usuarios-id"></a>
##### `DELETE /Usuarios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios-paged"></a>
##### `GET /Usuarios/Paged?CorporativoId={CorporativoId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CorporativoId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios-id-roles"></a>
##### `GET /Usuarios/{id}/Roles`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios-id-sucursales"></a>
##### `GET /Usuarios/{id}/Sucursales`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios"></a>
##### `GET /Usuarios`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios-id"></a>
##### `GET /Usuarios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-usuarios-2"></a>
##### `GET /Usuarios?email={email}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `email` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-usuarios-rol"></a>
##### `POST /Usuarios/Rol`

**Body:** [UsuarioRolEscrituraDto](#modelo-usuariorolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-usuarios-sucursales"></a>
##### `POST /Usuarios/Sucursales`

**Body:** Collection of [UsuarioSucursalEscrituraDto](#modelo-usuariosucursalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-usuarios"></a>
##### `POST /Usuarios`

**Body:** [UsuarioEscrituraDto](#modelo-usuarioescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-usuarios-id"></a>
##### `PUT /Usuarios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [UsuarioEscrituraDto](#modelo-usuarioescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-asistencia-y-biom-tricos"></a>
### Asistencia y biométricos

Controladores: [Asistencia](#ctrl-asistencia), [AsistenciaEmpleado](#ctrl-asistenciaempleado), [AsistenciaNominasNoFiscales](#ctrl-asistencianominasnofiscales), [Biometrico](#ctrl-biometrico), [Biotime](#ctrl-biotime), [EmpleadosBiotime](#ctrl-empleadosbiotime), [Turnos](#ctrl-turnos)

<a id="ctrl-asistencia"></a>
#### Asistencia

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Asistencia/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`](#ep-get-asistencia-empresa-empresa) |  |
| `GET` | [`Asistencia/Estatus/{estatusEmpleado}/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`](#ep-get-asistencia-estatus-estatusempleado-empresa-empresa) |  |
| `POST` | [`Asistencia/PostFoto`](#ep-post-asistencia-postfoto) | [AsistenciaEscrituraDto](#modelo-asistenciaescrituradto) |
| `POST` | [`Asistencia`](#ep-post-asistencia) | [AsistenciaEscrituraDto](#modelo-asistenciaescrituradto) |
| `PUT` | [`Asistencia/ActualizarAutorizacion`](#ep-put-asistencia-actualizarautorizacion) | Collection of integer |
| `PUT` | [`Asistencia/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`](#ep-put-asistencia-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`Asistencia/Nomina/ActualizarIncidencias/{idUsuario}/Corporativo/{CorporativoId}`](#ep-put-asistencia-nomina-actualizarincidencias-idusuario-corporativo-corporativoid) | Collection of [AsistenciaEnviarIncidenciaDto](#modelo-asistenciaenviarincidenciadto) |
| `PUT` | [`Asistencia/ActualizarAsistencia/{NumeroDia}/AsistenciaId/{AsistenciaId}`](#ep-put-asistencia-actualizarasistencia-numerodia-asistenciaid-asistenciaid) |  |

<a id="ep-get-asistencia-empresa-empresa"></a>
##### `GET /Asistencia/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistencia-estatus-estatusempleado-empresa-empresa"></a>
##### `GET /Asistencia/Estatus/{estatusEmpleado}/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `estatusEmpleado` | ruta | integer | Sí |  |
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistencia-postfoto"></a>
##### `POST /Asistencia/PostFoto`

**Body:** [AsistenciaEscrituraDto](#modelo-asistenciaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistencia"></a>
##### `POST /Asistencia`

**Body:** [AsistenciaEscrituraDto](#modelo-asistenciaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistencia-actualizarautorizacion"></a>
##### `PUT /Asistencia/ActualizarAutorizacion`

**Body:** Collection of integer

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistencia-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid"></a>
##### `PUT /Asistencia/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idUsuario` | ruta | integer | Sí |  |
| `AsistenciaId` | ruta | integer | Sí |  |

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistencia-nomina-actualizarincidencias-idusuario-corporativo-corporativoid"></a>
##### `PUT /Asistencia/Nomina/ActualizarIncidencias/{idUsuario}/Corporativo/{CorporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idUsuario` | ruta | integer | Sí |  |
| `CorporativoId` | ruta | integer | Sí |  |

**Body:** Collection of [AsistenciaEnviarIncidenciaDto](#modelo-asistenciaenviarincidenciadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistencia-actualizarasistencia-numerodia-asistenciaid-asistenciaid"></a>
##### `PUT /Asistencia/ActualizarAsistencia/{NumeroDia}/AsistenciaId/{AsistenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `NumeroDia` | ruta | integer | Sí |  |
| `AsistenciaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-asistenciaempleado"></a>
#### AsistenciaEmpleado

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`AsistenciaEmpleado/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}&fechaRegistro={fechaRegistro}`](#ep-get-asistenciaempleado-empresa-empresa) ✅ |  |
| `GET` | [`AsistenciaEmpleado/Empresa/Auditable/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`](#ep-get-asistenciaempleado-empresa-auditable-empresa) |  |
| `GET` | [`AsistenciaEmpleado/Empresa/AuditableNF/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`](#ep-get-asistenciaempleado-empresa-auditablenf-empresa) |  |
| `GET` | [`AsistenciaEmpleado/Estatus/{estatusEmpleado}/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`](#ep-get-asistenciaempleado-estatus-estatusempleado-empresa-empresa) |  |
| `GET` | [`AsistenciaEmpleado/FechasPendientesAutorizadas/{nominaId}`](#ep-get-asistenciaempleado-fechaspendientesautorizadas-nominaid) |  |
| `GET` | [`AsistenciaEmpleado/Empresa/EntradasSalidas/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaCatalogo={nominaCatalogo}`](#ep-get-asistenciaempleado-empresa-entradassalidas-empresa) |  |
| `POST` | [`AsistenciaEmpleado/PostSalida`](#ep-post-asistenciaempleado-postsalida) | [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto) |
| `POST` | [`AsistenciaEmpleado/Descanso`](#ep-post-asistenciaempleado-descanso) | Collection of [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto) |
| `POST` | [`AsistenciaEmpleado/PostFoto`](#ep-post-asistenciaempleado-postfoto) ✅ | [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto) |
| `POST` | [`AsistenciaEmpleado/SincronizarAsistenciaDiaria`](#ep-post-asistenciaempleado-sincronizarasistenciadiaria) | date |
| `POST` | [`AsistenciaEmpleado/PostComentario`](#ep-post-asistenciaempleado-postcomentario) | [AsistenciaComentarioDto](#modelo-asistenciacomentariodto) |
| `POST` | [`AsistenciaEmpleado/PostFechaNominaAutorizada`](#ep-post-asistenciaempleado-postfechanominaautorizada) | [AsistenciaEmpleadoFechaNominaAutorizadaDto](#modelo-asistenciaempleadofechanominaautorizadadto) |
| `POST` | [`AsistenciaEmpleado`](#ep-post-asistenciaempleado) ✅ | [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto) |
| `PUT` | [`AsistenciaEmpleado/ActualizarAutorizacion`](#ep-put-asistenciaempleado-actualizarautorizacion) | Collection of integer |
| `PUT` | [`AsistenciaEmpleado/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`](#ep-put-asistenciaempleado-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`AsistenciaEmpleado/EditarHora`](#ep-put-asistenciaempleado-editarhora) ✅ | [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto) |
| `PUT` | [`AsistenciaEmpleado/Nomina/ActualizarIncidencias/{idUsuario}/Corporativo/{CorporativoId}/{nominaId}`](#ep-put-asistenciaempleado-nomina-actualizarincidencias-idusuario-corporativo-corporativoid-nominaid) | Collection of [AsistenciaEnviarIncidenciaDto](#modelo-asistenciaenviarincidenciadto) |
| `PUT` | [`AsistenciaEmpleado/ActualizarAsistencia/AsistenciaId`](#ep-put-asistenciaempleado-actualizarasistencia-asistenciaid) | integer |

<a id="ep-get-asistenciaempleado-empresa-empresa"></a>
##### `GET /AsistenciaEmpleado/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}&fechaRegistro={fechaRegistro}` ✅

Lo usa la app: `AsistenciaDataSourceImpl.getAsistencias`.

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |
| `fechaRegistro` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistenciaempleado-empresa-auditable-empresa"></a>
##### `GET /AsistenciaEmpleado/Empresa/Auditable/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistenciaempleado-empresa-auditablenf-empresa"></a>
##### `GET /AsistenciaEmpleado/Empresa/AuditableNF/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistenciaempleado-estatus-estatusempleado-empresa-empresa"></a>
##### `GET /AsistenciaEmpleado/Estatus/{estatusEmpleado}/Empresa/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaId={nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `estatusEmpleado` | ruta | integer | Sí |  |
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistenciaempleado-fechaspendientesautorizadas-nominaid"></a>
##### `GET /AsistenciaEmpleado/FechasPendientesAutorizadas/{nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nominaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-asistenciaempleado-empresa-entradassalidas-empresa"></a>
##### `GET /AsistenciaEmpleado/Empresa/EntradasSalidas/{empresa}?fechaInicio={fechaInicio}&fechaFin={fechaFin}&nominaCatalogo={nominaCatalogo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | ruta | integer | Sí |  |
| `fechaInicio` | query | string | Sí |  |
| `fechaFin` | query | string | Sí |  |
| `nominaCatalogo` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado-postsalida"></a>
##### `POST /AsistenciaEmpleado/PostSalida`

**Body:** [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado-descanso"></a>
##### `POST /AsistenciaEmpleado/Descanso`

**Body:** Collection of [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado-postfoto"></a>
##### `POST /AsistenciaEmpleado/PostFoto` ✅

Lo usa la app: `AsistenciaDataSourceImpl.guardarFoto`.

**Body:** [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto)

> `foto` va como base64 puro de la imagen JPEG, **sin** el prefijo `data:image/...;base64,`. Con el prefijo, o con IDs que no existen, el servidor responde `400` con `"Error interno del sistema, favor de ponerte en contacto con soporte."`.

**Respuesta:** `201 Created` con un número en el body (p. ej. `286`); probablemente el id del registro guardado (sin confirmar con el backend).

<a id="ep-post-asistenciaempleado-sincronizarasistenciadiaria"></a>
##### `POST /AsistenciaEmpleado/SincronizarAsistenciaDiaria`

**Body:** date

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado-postcomentario"></a>
##### `POST /AsistenciaEmpleado/PostComentario`

**Body:** [AsistenciaComentarioDto](#modelo-asistenciacomentariodto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado-postfechanominaautorizada"></a>
##### `POST /AsistenciaEmpleado/PostFechaNominaAutorizada`

**Body:** [AsistenciaEmpleadoFechaNominaAutorizadaDto](#modelo-asistenciaempleadofechanominaautorizadadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistenciaempleado"></a>
##### `POST /AsistenciaEmpleado` ✅

Lo usa la app: `AsistenciaDataSourceImpl.registrarAsistencia`.

**Body:** [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistenciaempleado-actualizarautorizacion"></a>
##### `PUT /AsistenciaEmpleado/ActualizarAutorizacion`

**Body:** Collection of integer

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistenciaempleado-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid"></a>
##### `PUT /AsistenciaEmpleado/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idUsuario` | ruta | integer | Sí |  |
| `AsistenciaId` | ruta | integer | Sí |  |

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistenciaempleado-editarhora"></a>
##### `PUT /AsistenciaEmpleado/EditarHora` ✅

Lo usa la app: `AsistenciaDataSourceImpl.editarHora`.

**Body:** [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistenciaempleado-nomina-actualizarincidencias-idusuario-corporativo-corporativoid-nominaid"></a>
##### `PUT /AsistenciaEmpleado/Nomina/ActualizarIncidencias/{idUsuario}/Corporativo/{CorporativoId}/{nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idUsuario` | ruta | integer | Sí |  |
| `CorporativoId` | ruta | integer | Sí |  |
| `nominaId` | ruta | integer | Sí |  |

**Body:** Collection of [AsistenciaEnviarIncidenciaDto](#modelo-asistenciaenviarincidenciadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-asistenciaempleado-actualizarasistencia-asistenciaid"></a>
##### `PUT /AsistenciaEmpleado/ActualizarAsistencia/AsistenciaId`

**Body:** integer

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-asistencianominasnofiscales"></a>
#### AsistenciaNominasNoFiscales

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`AsistenciaNominasNF/Nomina/{nominaId}`](#ep-get-asistencianominasnf-nomina-nominaid) |  |
| `POST` | [`AsistenciaNominasNF/PostReporteNominaNF`](#ep-post-asistencianominasnf-postreportenominanf) | [AsistenciaNominaNoFiscalEscrituraDto](#modelo-asistencianominanofiscalescrituradto) |

<a id="ep-get-asistencianominasnf-nomina-nominaid"></a>
##### `GET /AsistenciaNominasNF/Nomina/{nominaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nominaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-asistencianominasnf-postreportenominanf"></a>
##### `POST /AsistenciaNominasNF/PostReporteNominaNF`

**Body:** [AsistenciaNominaNoFiscalEscrituraDto](#modelo-asistencianominanofiscalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-biometrico"></a>
#### Biometrico

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`iclock/cdata?SN={SN}&UserID={UserID}&CheckTime={CheckTime}`](#ep-get-iclock-cdata) |  |
| `GET` | [`iclock/getrequest`](#ep-get-iclock-getrequest) |  |
| `POST` | [`iclock/asistencia`](#ep-post-iclock-asistencia) | [IclockTransactionDto](#modelo-iclocktransactiondto) |

<a id="ep-get-iclock-cdata"></a>
##### `GET /iclock/cdata?SN={SN}&UserID={UserID}&CheckTime={CheckTime}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `SN` | query | string | No |  |
| `UserID` | query | string | No |  |
| `CheckTime` | query | string | No |  |

**Respuesta:** `HttpResponseMessage Name Description Type Additional information Version Version None. Content HttpContent None. StatusCode HttpStatusCode None. ReasonPhrase string None. Headers Collection of Object None. RequestMessage HttpRequestMessage None. IsSuccessStatusCode boolean None. © 2026 - API Nomina - Conciliacion es un recurso desarrollado por el area de Desarrollo Web de AddControl`

<a id="ep-get-iclock-getrequest"></a>
##### `GET /iclock/getrequest`

**Respuesta:** `HttpResponseMessage Name Description Type Additional information Version Version None. Content HttpContent None. StatusCode HttpStatusCode None. ReasonPhrase string None. Headers Collection of Object None. RequestMessage HttpRequestMessage None. IsSuccessStatusCode boolean None. © 2026 - API Nomina - Conciliacion es un recurso desarrollado por el area de Desarrollo Web de AddControl`

<a id="ep-post-iclock-asistencia"></a>
##### `POST /iclock/asistencia`

**Body:** [IclockTransactionDto](#modelo-iclocktransactiondto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-biotime"></a>
#### Biotime

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Biotime/asyncTransactions`](#ep-get-biotime-asynctransactions) |  |

<a id="ep-get-biotime-asynctransactions"></a>
##### `GET /Biotime/asyncTransactions`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosbiotime"></a>
#### EmpleadosBiotime

| Método | Ruta | Body |
|---|---|---|
| `POST` | [`BiotimeEmpleados/BioTime`](#ep-post-biotimeempleados-biotime) | Collection of [BiotimeEmployeeDto](#modelo-biotimeemployeedto) |

<a id="ep-post-biotimeempleados-biotime"></a>
##### `POST /BiotimeEmpleados/BioTime`

**Body:** Collection of [BiotimeEmployeeDto](#modelo-biotimeemployeedto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-turnos"></a>
#### Turnos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Turnos`](#ep-get-turnos) |  |
| `GET` | [`Turnos/{id}`](#ep-get-turnos-id) |  |
| `GET` | [`Turnos?nombre={nombre}`](#ep-get-turnos-2) |  |

<a id="ep-get-turnos"></a>
##### `GET /Turnos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-turnos-id"></a>
##### `GET /Turnos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-turnos-2"></a>
##### `GET /Turnos?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-empleados"></a>
### Empleados

Controladores: [Empleados](#ctrl-empleados), [EmpleadosDatosMedicos](#ctrl-empleadosdatosmedicos), [EmpleadosDocumentaciones](#ctrl-empleadosdocumentaciones), [EmpleadosDomicilios](#ctrl-empleadosdomicilios), [EmpleadosEstudios](#ctrl-empleadosestudios), [EmpleadosHistorial](#ctrl-empleadoshistorial), [EmpleadosMovimientos](#ctrl-empleadosmovimientos), [EmpleadosTipos](#ctrl-empleadostipos)

<a id="ctrl-empleados"></a>
#### Empleados

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/Paged?TipoEmpledoId={TipoEmpledoId}&EmpresaId={EmpresaId}&RegimenId={RegimenId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-empleados-paged) |  |
| `GET` | [`Empleados/Empresa?empresa={empresa}`](#ep-get-empleados-empresa) |  |
| `GET` | [`Empleados/Empresa/estatus?empresa={empresa}`](#ep-get-empleados-empresa-estatus) |  |
| `GET` | [`Empleados/Clave?clave={clave}`](#ep-get-empleados-clave) |  |
| `GET` | [`Empleados/Curp?curp={curp}`](#ep-get-empleados-curp) |  |
| `GET` | [`Empleados/Rfc?rfc={rfc}`](#ep-get-empleados-rfc) |  |
| `GET` | [`Empleados/Email?email={email}`](#ep-get-empleados-email) |  |
| `GET` | [`Empleados/Credenciales?Email={Email}&Pass={Pass}`](#ep-get-empleados-credenciales) |  |
| `GET` | [`Empleados`](#ep-get-empleados) |  |
| `GET` | [`Empleados/{id}`](#ep-get-empleados-id) |  |
| `POST` | [`Empleados/EmpleadoBiotime`](#ep-post-empleados-empleadobiotime) | Collection of [EmpleadoEscrituraDto](#modelo-empleadoescrituradto) |
| `POST` | [`Empleados`](#ep-post-empleados) | [EmpleadoEscrituraDto](#modelo-empleadoescrituradto) |
| `PUT` | [`Empleados/{id}/Subcontratacion`](#ep-put-empleados-id-subcontratacion) | [EmpleadoSubcontratacionEscrituraDto](#modelo-empleadosubcontratacionescrituradto) |
| `PUT` | [`Empleados/{id}/DarDeBaja`](#ep-put-empleados-id-dardebaja) |  |
| `PUT` | [`Empleados/{id}/Reintegrar`](#ep-put-empleados-id-reintegrar) |  |
| `PUT` | [`Empleados/{id}`](#ep-put-empleados-id) | [EmpleadoEscrituraDto](#modelo-empleadoescrituradto) |

<a id="ep-get-empleados-paged"></a>
##### `GET /Empleados/Paged?TipoEmpledoId={TipoEmpledoId}&EmpresaId={EmpresaId}&RegimenId={RegimenId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `TipoEmpledoId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |
| `RegimenId` | query | integer | No |  |
| `EstatusId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-empresa"></a>
##### `GET /Empleados/Empresa?empresa={empresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-empresa-estatus"></a>
##### `GET /Empleados/Empresa/estatus?empresa={empresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-clave"></a>
##### `GET /Empleados/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-curp"></a>
##### `GET /Empleados/Curp?curp={curp}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `curp` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-rfc"></a>
##### `GET /Empleados/Rfc?rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-email"></a>
##### `GET /Empleados/Email?email={email}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `email` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-credenciales"></a>
##### `GET /Empleados/Credenciales?Email={Email}&Pass={Pass}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Email` | query | string | No |  |
| `Pass` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados"></a>
##### `GET /Empleados`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id"></a>
##### `GET /Empleados/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-empleadobiotime"></a>
##### `POST /Empleados/EmpleadoBiotime`

**Body:** Collection of [EmpleadoEscrituraDto](#modelo-empleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados"></a>
##### `POST /Empleados`

**Body:** [EmpleadoEscrituraDto](#modelo-empleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-id-subcontratacion"></a>
##### `PUT /Empleados/{id}/Subcontratacion`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoSubcontratacionEscrituraDto](#modelo-empleadosubcontratacionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-id-dardebaja"></a>
##### `PUT /Empleados/{id}/DarDeBaja`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-id-reintegrar"></a>
##### `PUT /Empleados/{id}/Reintegrar`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-id"></a>
##### `PUT /Empleados/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoEscrituraDto](#modelo-empleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosdatosmedicos"></a>
#### EmpleadosDatosMedicos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/DatosMedicos`](#ep-get-empleados-datosmedicos) |  |
| `GET` | [`Empleados/DatosMedicos/{id}`](#ep-get-empleados-datosmedicos-id) |  |
| `GET` | [`Empleados/{id}/DatosMedicos`](#ep-get-empleados-id-datosmedicos) |  |
| `POST` | [`Empleados/DatosMedicos`](#ep-post-empleados-datosmedicos) | [EmpleadoDatosMedicosEscrituraDto](#modelo-empleadodatosmedicosescrituradto) |
| `PUT` | [`Empleados/DatosMedicos/{id}`](#ep-put-empleados-datosmedicos-id) | [EmpleadoDatosMedicosEscrituraDto](#modelo-empleadodatosmedicosescrituradto) |

<a id="ep-get-empleados-datosmedicos"></a>
##### `GET /Empleados/DatosMedicos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-datosmedicos-id"></a>
##### `GET /Empleados/DatosMedicos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id-datosmedicos"></a>
##### `GET /Empleados/{id}/DatosMedicos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-datosmedicos"></a>
##### `POST /Empleados/DatosMedicos`

**Body:** [EmpleadoDatosMedicosEscrituraDto](#modelo-empleadodatosmedicosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-datosmedicos-id"></a>
##### `PUT /Empleados/DatosMedicos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoDatosMedicosEscrituraDto](#modelo-empleadodatosmedicosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosdocumentaciones"></a>
#### EmpleadosDocumentaciones

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Empleados/Documentacion/{id}`](#ep-delete-empleados-documentacion-id) |  |
| `GET` | [`Empleados/Documentacion`](#ep-get-empleados-documentacion) |  |
| `GET` | [`Empleados/Documentacion/{id}`](#ep-get-empleados-documentacion-id) |  |
| `GET` | [`Empleados/{id}/Documentacion`](#ep-get-empleados-id-documentacion) |  |
| `POST` | [`Empleados/Documentacion`](#ep-post-empleados-documentacion) | [EmpleadoDocumentacionesEscrituraDto](#modelo-empleadodocumentacionesescrituradto) |
| `PUT` | [`Empleados/Documentacion/{id}`](#ep-put-empleados-documentacion-id) | [EmpleadoDocumentacionesEscrituraDto](#modelo-empleadodocumentacionesescrituradto) |

<a id="ep-delete-empleados-documentacion-id"></a>
##### `DELETE /Empleados/Documentacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-documentacion"></a>
##### `GET /Empleados/Documentacion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-documentacion-id"></a>
##### `GET /Empleados/Documentacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id-documentacion"></a>
##### `GET /Empleados/{id}/Documentacion`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-documentacion"></a>
##### `POST /Empleados/Documentacion`

**Body:** [EmpleadoDocumentacionesEscrituraDto](#modelo-empleadodocumentacionesescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-documentacion-id"></a>
##### `PUT /Empleados/Documentacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoDocumentacionesEscrituraDto](#modelo-empleadodocumentacionesescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosdomicilios"></a>
#### EmpleadosDomicilios

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/Domicilios`](#ep-get-empleados-domicilios) |  |
| `GET` | [`Empleados/Domicilios/{id}`](#ep-get-empleados-domicilios-id) |  |
| `GET` | [`Empleados/{id}/Domicilios`](#ep-get-empleados-id-domicilios) |  |
| `POST` | [`Empleados/Domicilios`](#ep-post-empleados-domicilios) | [EmpleadoDireccionEscrituraDto](#modelo-empleadodireccionescrituradto) |
| `PUT` | [`Empleados/Domicilios/{id}`](#ep-put-empleados-domicilios-id) | [EmpleadoDireccionEscrituraDto](#modelo-empleadodireccionescrituradto) |

<a id="ep-get-empleados-domicilios"></a>
##### `GET /Empleados/Domicilios`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-domicilios-id"></a>
##### `GET /Empleados/Domicilios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id-domicilios"></a>
##### `GET /Empleados/{id}/Domicilios`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-domicilios"></a>
##### `POST /Empleados/Domicilios`

**Body:** [EmpleadoDireccionEscrituraDto](#modelo-empleadodireccionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-domicilios-id"></a>
##### `PUT /Empleados/Domicilios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoDireccionEscrituraDto](#modelo-empleadodireccionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosestudios"></a>
#### EmpleadosEstudios

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/Estudios`](#ep-get-empleados-estudios) |  |
| `GET` | [`Empleados/Estudios/{id}`](#ep-get-empleados-estudios-id) |  |
| `GET` | [`Empleados/{id}/Estudios`](#ep-get-empleados-id-estudios) |  |
| `POST` | [`Empleados/Estudios`](#ep-post-empleados-estudios) | [EmpleadoEstudiosEscrituraDto](#modelo-empleadoestudiosescrituradto) |
| `PUT` | [`Empleados/Estudios/{id}`](#ep-put-empleados-estudios-id) | [EmpleadoEstudiosEscrituraDto](#modelo-empleadoestudiosescrituradto) |

<a id="ep-get-empleados-estudios"></a>
##### `GET /Empleados/Estudios`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-estudios-id"></a>
##### `GET /Empleados/Estudios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id-estudios"></a>
##### `GET /Empleados/{id}/Estudios`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-estudios"></a>
##### `POST /Empleados/Estudios`

**Body:** [EmpleadoEstudiosEscrituraDto](#modelo-empleadoestudiosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-estudios-id"></a>
##### `PUT /Empleados/Estudios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoEstudiosEscrituraDto](#modelo-empleadoestudiosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadoshistorial"></a>
#### EmpleadosHistorial

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/Historial/{id}`](#ep-get-empleados-historial-id) |  |

<a id="ep-get-empleados-historial-id"></a>
##### `GET /Empleados/Historial/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadosmovimientos"></a>
#### EmpleadosMovimientos

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Empleados/Movimientos/{id}`](#ep-delete-empleados-movimientos-id) |  |
| `GET` | [`Empleados/Movimientos`](#ep-get-empleados-movimientos) |  |
| `GET` | [`Empleados/Movimientos/{id}`](#ep-get-empleados-movimientos-id) |  |
| `GET` | [`Empleados/{id}/Movimientos`](#ep-get-empleados-id-movimientos) |  |
| `POST` | [`Empleados/Movimientos`](#ep-post-empleados-movimientos) | [EmpleadoMovimientoEscrituraDto](#modelo-empleadomovimientoescrituradto) |
| `PUT` | [`Empleados/Movimientos/{id}`](#ep-put-empleados-movimientos-id) | [EmpleadoMovimientoEscrituraDto](#modelo-empleadomovimientoescrituradto) |

<a id="ep-delete-empleados-movimientos-id"></a>
##### `DELETE /Empleados/Movimientos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-movimientos"></a>
##### `GET /Empleados/Movimientos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-movimientos-id"></a>
##### `GET /Empleados/Movimientos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-id-movimientos"></a>
##### `GET /Empleados/{id}/Movimientos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empleados-movimientos"></a>
##### `POST /Empleados/Movimientos`

**Body:** [EmpleadoMovimientoEscrituraDto](#modelo-empleadomovimientoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empleados-movimientos-id"></a>
##### `PUT /Empleados/Movimientos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpleadoMovimientoEscrituraDto](#modelo-empleadomovimientoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empleadostipos"></a>
#### EmpleadosTipos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empleados/Tipos`](#ep-get-empleados-tipos) |  |
| `GET` | [`Empleados/Tipos/{id}`](#ep-get-empleados-tipos-id) |  |
| `GET` | [`Empleados/Tipos?nombre={nombre}`](#ep-get-empleados-tipos-2) |  |

<a id="ep-get-empleados-tipos"></a>
##### `GET /Empleados/Tipos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-tipos-id"></a>
##### `GET /Empleados/Tipos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empleados-tipos-2"></a>
##### `GET /Empleados/Tipos?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-empresas-y-organizaci-n"></a>
### Empresas y organización

Controladores: [Clasificaciones](#ctrl-clasificaciones), [ConfiguracionConexiones](#ctrl-configuracionconexiones), [Dashboard](#ctrl-dashboard), [Departamentos](#ctrl-departamentos), [Empresas](#ctrl-empresas), [EmpresasCorreos](#ctrl-empresascorreos), [EmpresasFiel](#ctrl-empresasfiel), [EmpresasRegistrosPatronales](#ctrl-empresasregistrospatronales), [EmpresasTimbrado](#ctrl-empresastimbrado), [EsquemasPago](#ctrl-esquemaspago), [Proveedores](#ctrl-proveedores), [ProveedoresTipos](#ctrl-proveedorestipos), [Puestos](#ctrl-puestos), [Sucursales](#ctrl-sucursales)

<a id="ctrl-clasificaciones"></a>
#### Clasificaciones

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Clasificaciones`](#ep-get-clasificaciones) |  |
| `GET` | [`Clasificaciones/{id}`](#ep-get-clasificaciones-id) |  |

<a id="ep-get-clasificaciones"></a>
##### `GET /Clasificaciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-clasificaciones-id"></a>
##### `GET /Clasificaciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-configuracionconexiones"></a>
#### ConfiguracionConexiones

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`ConfiguracionConexiones/{id}`](#ep-delete-configuracionconexiones-id) |  |
| `GET` | [`ConfiguracionConexion/Empresa/{empresaRFC}`](#ep-get-configuracionconexion-empresa-empresarfc) |  |
| `GET` | [`ConfiguracionConexiones`](#ep-get-configuracionconexiones) |  |
| `GET` | [`ConfiguracionConexiones/{id}`](#ep-get-configuracionconexiones-id) |  |
| `POST` | [`ConfiguracionConexion/Agregar`](#ep-post-configuracionconexion-agregar) | [ConfiguracionConexionEscrituraDto](#modelo-configuracionconexionescrituradto) |
| `PUT` | [`ConfiguracionConexion/Modificar/{id}`](#ep-put-configuracionconexion-modificar-id) | [ConfiguracionConexionEscrituraDto](#modelo-configuracionconexionescrituradto) |

<a id="ep-delete-configuracionconexiones-id"></a>
##### `DELETE /ConfiguracionConexiones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-configuracionconexion-empresa-empresarfc"></a>
##### `GET /ConfiguracionConexion/Empresa/{empresaRFC}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaRFC` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-configuracionconexiones"></a>
##### `GET /ConfiguracionConexiones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-configuracionconexiones-id"></a>
##### `GET /ConfiguracionConexiones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-configuracionconexion-agregar"></a>
##### `POST /ConfiguracionConexion/Agregar`

**Body:** [ConfiguracionConexionEscrituraDto](#modelo-configuracionconexionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-configuracionconexion-modificar-id"></a>
##### `PUT /ConfiguracionConexion/Modificar/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ConfiguracionConexionEscrituraDto](#modelo-configuracionconexionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-dashboard"></a>
#### Dashboard

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Dashboard`](#ep-get-dashboard) |  |

<a id="ep-get-dashboard"></a>
##### `GET /Dashboard`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-departamentos"></a>
#### Departamentos

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Departamentos/{id}`](#ep-delete-departamentos-id) |  |
| `GET` | [`Departamentos/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-departamentos-paged) |  |
| `GET` | [`Departamentos/Clave?clave={clave}`](#ep-get-departamentos-clave) |  |
| `GET` | [`Departamentos/Nombre?nombre={nombre}`](#ep-get-departamentos-nombre) |  |
| `GET` | [`Departamentos/Empresa?idEmpresa={idEmpresa}`](#ep-get-departamentos-empresa) |  |
| `GET` | [`Departamentos`](#ep-get-departamentos) |  |
| `GET` | [`Departamentos/{id}`](#ep-get-departamentos-id) |  |
| `POST` | [`Departamentos`](#ep-post-departamentos) | [DepartamentoEscrituraDto](#modelo-departamentoescrituradto) |
| `PUT` | [`Departamentos/{id}`](#ep-put-departamentos-id) | [DepartamentoEscrituraDto](#modelo-departamentoescrituradto) |

<a id="ep-delete-departamentos-id"></a>
##### `DELETE /Departamentos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos-paged"></a>
##### `GET /Departamentos/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos-clave"></a>
##### `GET /Departamentos/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos-nombre"></a>
##### `GET /Departamentos/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos-empresa"></a>
##### `GET /Departamentos/Empresa?idEmpresa={idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos"></a>
##### `GET /Departamentos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-departamentos-id"></a>
##### `GET /Departamentos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-departamentos"></a>
##### `POST /Departamentos`

**Body:** [DepartamentoEscrituraDto](#modelo-departamentoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-departamentos-id"></a>
##### `PUT /Departamentos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [DepartamentoEscrituraDto](#modelo-departamentoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empresas"></a>
#### Empresas

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Empresas/{id}`](#ep-delete-empresas-id) |  |
| `GET` | [`Empresas`](#ep-get-empresas) |  |
| `GET` | [`Empresas/{id}`](#ep-get-empresas-id) |  |
| `GET` | [`Empresas?rfc={rfc}`](#ep-get-empresas-2) |  |
| `POST` | [`Empresas`](#ep-post-empresas) | [EmpresaEscrituraDto](#modelo-empresaescrituradto) |
| `PUT` | [`Empresas/{id}`](#ep-put-empresas-id) | [EmpresaEscrituraDto](#modelo-empresaescrituradto) |

<a id="ep-delete-empresas-id"></a>
##### `DELETE /Empresas/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas"></a>
##### `GET /Empresas`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-id"></a>
##### `GET /Empresas/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-2"></a>
##### `GET /Empresas?rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empresas"></a>
##### `POST /Empresas`

**Body:** [EmpresaEscrituraDto](#modelo-empresaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empresas-id"></a>
##### `PUT /Empresas/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpresaEscrituraDto](#modelo-empresaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empresascorreos"></a>
#### EmpresasCorreos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empresas/Correos`](#ep-get-empresas-correos) |  |
| `GET` | [`Empresas/Correos/{id}`](#ep-get-empresas-correos-id) |  |
| `GET` | [`Empresas/{id}/Correos`](#ep-get-empresas-id-correos) |  |
| `POST` | [`Empresas/Correos`](#ep-post-empresas-correos) | [EmpresaCorreoEscrituraDto](#modelo-empresacorreoescrituradto) |
| `PUT` | [`Empresas/{id}/Correos`](#ep-put-empresas-id-correos) | [EmpresaCorreoEscrituraDto](#modelo-empresacorreoescrituradto) |

<a id="ep-get-empresas-correos"></a>
##### `GET /Empresas/Correos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-correos-id"></a>
##### `GET /Empresas/Correos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-id-correos"></a>
##### `GET /Empresas/{id}/Correos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empresas-correos"></a>
##### `POST /Empresas/Correos`

**Body:** [EmpresaCorreoEscrituraDto](#modelo-empresacorreoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empresas-id-correos"></a>
##### `PUT /Empresas/{id}/Correos`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpresaCorreoEscrituraDto](#modelo-empresacorreoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empresasfiel"></a>
#### EmpresasFiel

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empresas/Fiel`](#ep-get-empresas-fiel) |  |
| `GET` | [`Empresas/Fiel/{id}`](#ep-get-empresas-fiel-id) |  |
| `GET` | [`Empresas/{id}/Fiel`](#ep-get-empresas-id-fiel) |  |
| `POST` | [`Empresas/Fiel`](#ep-post-empresas-fiel) | [EmpresaFielEscrituraDto](#modelo-empresafielescrituradto) |
| `PUT` | [`Empresas/{id}/Fiel`](#ep-put-empresas-id-fiel) | [EmpresaFielEscrituraDto](#modelo-empresafielescrituradto) |

<a id="ep-get-empresas-fiel"></a>
##### `GET /Empresas/Fiel`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-fiel-id"></a>
##### `GET /Empresas/Fiel/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-id-fiel"></a>
##### `GET /Empresas/{id}/Fiel`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empresas-fiel"></a>
##### `POST /Empresas/Fiel`

**Body:** [EmpresaFielEscrituraDto](#modelo-empresafielescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empresas-id-fiel"></a>
##### `PUT /Empresas/{id}/Fiel`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpresaFielEscrituraDto](#modelo-empresafielescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empresasregistrospatronales"></a>
#### EmpresasRegistrosPatronales

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empresas/RegistrosPatronales`](#ep-get-empresas-registrospatronales) |  |
| `GET` | [`Empresas/RegistrosPatronales/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-empresas-registrospatronales-paged) |  |
| `GET` | [`Empresas/RegistrosPatronales/{id}`](#ep-get-empresas-registrospatronales-id) |  |
| `GET` | [`Empresas/{id}/RegistrosPatronales`](#ep-get-empresas-id-registrospatronales) |  |
| `GET` | [`Empresas/RegistrosPatronales?clave={clave}`](#ep-get-empresas-registrospatronales-2) |  |
| `POST` | [`Empresas/RegistrosPatronales`](#ep-post-empresas-registrospatronales) | [RegistroPatronalEscrituraDto](#modelo-registropatronalescrituradto) |
| `PUT` | [`Empresas/{id}/RegistrosPatronales`](#ep-put-empresas-id-registrospatronales) | [RegistroPatronalEscrituraDto](#modelo-registropatronalescrituradto) |

<a id="ep-get-empresas-registrospatronales"></a>
##### `GET /Empresas/RegistrosPatronales`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-registrospatronales-paged"></a>
##### `GET /Empresas/RegistrosPatronales/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-registrospatronales-id"></a>
##### `GET /Empresas/RegistrosPatronales/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-id-registrospatronales"></a>
##### `GET /Empresas/{id}/RegistrosPatronales`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-registrospatronales-2"></a>
##### `GET /Empresas/RegistrosPatronales?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empresas-registrospatronales"></a>
##### `POST /Empresas/RegistrosPatronales`

**Body:** [RegistroPatronalEscrituraDto](#modelo-registropatronalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empresas-id-registrospatronales"></a>
##### `PUT /Empresas/{id}/RegistrosPatronales`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [RegistroPatronalEscrituraDto](#modelo-registropatronalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-empresastimbrado"></a>
#### EmpresasTimbrado

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Empresas/Timbrado`](#ep-get-empresas-timbrado) |  |
| `GET` | [`Empresas/Timbrado/{id}`](#ep-get-empresas-timbrado-id) |  |
| `GET` | [`Empresas/{id}/Timbrado`](#ep-get-empresas-id-timbrado) |  |
| `POST` | [`Empresas/Timbrado`](#ep-post-empresas-timbrado) | [EmpresaTimbradoEscrituraDto](#modelo-empresatimbradoescrituradto) |
| `PUT` | [`Empresas/{id}/Timbrado`](#ep-put-empresas-id-timbrado) | [EmpresaTimbradoEscrituraDto](#modelo-empresatimbradoescrituradto) |

<a id="ep-get-empresas-timbrado"></a>
##### `GET /Empresas/Timbrado`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-timbrado-id"></a>
##### `GET /Empresas/Timbrado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-empresas-id-timbrado"></a>
##### `GET /Empresas/{id}/Timbrado`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-empresas-timbrado"></a>
##### `POST /Empresas/Timbrado`

**Body:** [EmpresaTimbradoEscrituraDto](#modelo-empresatimbradoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-empresas-id-timbrado"></a>
##### `PUT /Empresas/{id}/Timbrado`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [EmpresaTimbradoEscrituraDto](#modelo-empresatimbradoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-esquemaspago"></a>
#### EsquemasPago

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`EsquemasPago/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-esquemaspago-paged) |  |
| `GET` | [`EsquemasPago/Puesto/{id}`](#ep-get-esquemaspago-puesto-id) |  |
| `GET` | [`EsquemasPago/Clasificacion/{id}`](#ep-get-esquemaspago-clasificacion-id) |  |
| `GET` | [`EsquemasPago/Puesto/{id}/Empresa/{idEmpresa}`](#ep-get-esquemaspago-puesto-id-empresa-idempresa) |  |
| `GET` | [`EsquemasPago`](#ep-get-esquemaspago) |  |
| `GET` | [`EsquemasPago/{id}`](#ep-get-esquemaspago-id) |  |
| `POST` | [`EsquemasPago`](#ep-post-esquemaspago) | [EsquemaPagoEscrituraDto](#modelo-esquemapagoescrituradto) |

<a id="ep-get-esquemaspago-paged"></a>
##### `GET /EsquemasPago/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-esquemaspago-puesto-id"></a>
##### `GET /EsquemasPago/Puesto/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-esquemaspago-clasificacion-id"></a>
##### `GET /EsquemasPago/Clasificacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-esquemaspago-puesto-id-empresa-idempresa"></a>
##### `GET /EsquemasPago/Puesto/{id}/Empresa/{idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `idEmpresa` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-esquemaspago"></a>
##### `GET /EsquemasPago`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-esquemaspago-id"></a>
##### `GET /EsquemasPago/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-esquemaspago"></a>
##### `POST /EsquemasPago`

**Body:** [EsquemaPagoEscrituraDto](#modelo-esquemapagoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-proveedores"></a>
#### Proveedores

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Proveedores/{id}`](#ep-delete-proveedores-id) |  |
| `GET` | [`Proveedores/Tipo/{id}`](#ep-get-proveedores-tipo-id) |  |
| `GET` | [`Proveedores`](#ep-get-proveedores) |  |
| `GET` | [`Proveedores/{id}`](#ep-get-proveedores-id) |  |
| `POST` | [`Proveedores`](#ep-post-proveedores) | [ProveedorEscrituraDto](#modelo-proveedorescrituradto) |
| `PUT` | [`Proveedores/{id}`](#ep-put-proveedores-id) | [ProveedorEscrituraDto](#modelo-proveedorescrituradto) |

<a id="ep-delete-proveedores-id"></a>
##### `DELETE /Proveedores/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-proveedores-tipo-id"></a>
##### `GET /Proveedores/Tipo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-proveedores"></a>
##### `GET /Proveedores`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-proveedores-id"></a>
##### `GET /Proveedores/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-proveedores"></a>
##### `POST /Proveedores`

**Body:** [ProveedorEscrituraDto](#modelo-proveedorescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-proveedores-id"></a>
##### `PUT /Proveedores/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ProveedorEscrituraDto](#modelo-proveedorescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-proveedorestipos"></a>
#### ProveedoresTipos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Proveedores/Tipos`](#ep-get-proveedores-tipos) |  |
| `GET` | [`Proveedores/Tipos/{id}`](#ep-get-proveedores-tipos-id) |  |

<a id="ep-get-proveedores-tipos"></a>
##### `GET /Proveedores/Tipos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-proveedores-tipos-id"></a>
##### `GET /Proveedores/Tipos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-puestos"></a>
#### Puestos

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Puestos/{id}`](#ep-delete-puestos-id) |  |
| `GET` | [`Puestos/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-puestos-paged) |  |
| `GET` | [`Puestos/Clave?clave={clave}`](#ep-get-puestos-clave) |  |
| `GET` | [`Puestos/Nombre?nombre={nombre}`](#ep-get-puestos-nombre) |  |
| `GET` | [`Puestos/Empresa?idEmpresa={idEmpresa}`](#ep-get-puestos-empresa) |  |
| `GET` | [`Puestos`](#ep-get-puestos) |  |
| `GET` | [`Puestos/{id}`](#ep-get-puestos-id) |  |
| `POST` | [`Puestos`](#ep-post-puestos) | [PuestoEscrituraDto](#modelo-puestoescrituradto) |
| `PUT` | [`Puestos/{id}`](#ep-put-puestos-id) | [PuestoEscrituraDto](#modelo-puestoescrituradto) |

<a id="ep-delete-puestos-id"></a>
##### `DELETE /Puestos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos-paged"></a>
##### `GET /Puestos/Paged?EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos-clave"></a>
##### `GET /Puestos/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos-nombre"></a>
##### `GET /Puestos/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos-empresa"></a>
##### `GET /Puestos/Empresa?idEmpresa={idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos"></a>
##### `GET /Puestos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-puestos-id"></a>
##### `GET /Puestos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-puestos"></a>
##### `POST /Puestos`

**Body:** [PuestoEscrituraDto](#modelo-puestoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-puestos-id"></a>
##### `PUT /Puestos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [PuestoEscrituraDto](#modelo-puestoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-sucursales"></a>
#### Sucursales

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Sucursales/{id}`](#ep-delete-sucursales-id) |  |
| `GET` | [`Sucursales/Paged?PaisId={PaisId}&EstadoId={EstadoId}&MunicipioId={MunicipioId}&EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-sucursales-paged) |  |
| `GET` | [`Sucursales/Nombre?nombre={nombre}`](#ep-get-sucursales-nombre) |  |
| `GET` | [`Sucursales/Clave?clave={clave}`](#ep-get-sucursales-clave) |  |
| `GET` | [`Sucursales/Empresa?idEmpresa={idEmpresa}`](#ep-get-sucursales-empresa) |  |
| `GET` | [`Sucursales`](#ep-get-sucursales) |  |
| `GET` | [`Sucursales/{id}`](#ep-get-sucursales-id) |  |
| `POST` | [`Sucursales`](#ep-post-sucursales) | [SucursalEscrituraDto](#modelo-sucursalescrituradto) |
| `PUT` | [`Sucursales/{id}`](#ep-put-sucursales-id) | [SucursalEscrituraDto](#modelo-sucursalescrituradto) |

<a id="ep-delete-sucursales-id"></a>
##### `DELETE /Sucursales/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales-paged"></a>
##### `GET /Sucursales/Paged?PaisId={PaisId}&EstadoId={EstadoId}&MunicipioId={MunicipioId}&EmpresaId={EmpresaId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `PaisId` | query | integer | No |  |
| `EstadoId` | query | integer | No |  |
| `MunicipioId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales-nombre"></a>
##### `GET /Sucursales/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales-clave"></a>
##### `GET /Sucursales/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales-empresa"></a>
##### `GET /Sucursales/Empresa?idEmpresa={idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales"></a>
##### `GET /Sucursales`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sucursales-id"></a>
##### `GET /Sucursales/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-sucursales"></a>
##### `POST /Sucursales`

**Body:** [SucursalEscrituraDto](#modelo-sucursalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-sucursales-id"></a>
##### `PUT /Sucursales/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [SucursalEscrituraDto](#modelo-sucursalescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-contratos"></a>
### Contratos

Controladores: [Contratos](#ctrl-contratos), [ContratosDesglose](#ctrl-contratosdesglose), [ContratosRetencionesExternas](#ctrl-contratosretencionesexternas), [ContratosTipoAplicacionBono](#ctrl-contratostipoaplicacionbono), [ContratosTipos](#ctrl-contratostipos)

<a id="ctrl-contratos"></a>
#### Contratos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Contratos/Paged?EmpresaId={EmpresaId}&SucursalId={SucursalId}&DepartamentoId={DepartamentoId}&RegimenId={RegimenId}&Estatus={Estatus}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-contratos-paged) |  |
| `GET` | [`Contratos/Empleado/{id}`](#ep-get-contratos-empleado-id) |  |
| `GET` | [`Contratos`](#ep-get-contratos) |  |
| `GET` | [`Contratos/{id}`](#ep-get-contratos-id) |  |
| `POST` | [`Contratos`](#ep-post-contratos) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`Contratos/{id}/InfoGeneral`](#ep-put-contratos-id-infogeneral) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`Contratos/{id}/InfoPago`](#ep-put-contratos-id-infopago) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`Contratos/{id}/InfoContratacion`](#ep-put-contratos-id-infocontratacion) | [ContratoEscrituraDto](#modelo-contratoescrituradto) |
| `PUT` | [`Contratos/{id}/DarDeBaja`](#ep-put-contratos-id-dardebaja) |  |

<a id="ep-get-contratos-paged"></a>
##### `GET /Contratos/Paged?EmpresaId={EmpresaId}&SucursalId={SucursalId}&DepartamentoId={DepartamentoId}&RegimenId={RegimenId}&Estatus={Estatus}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `DepartamentoId` | query | integer | No |  |
| `RegimenId` | query | integer | No |  |
| `Estatus` | query | [EstatusEnum](#modelo-estatusenum) | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-empleado-id"></a>
##### `GET /Contratos/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos"></a>
##### `GET /Contratos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-id"></a>
##### `GET /Contratos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-contratos"></a>
##### `POST /Contratos`

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-infogeneral"></a>
##### `PUT /Contratos/{id}/InfoGeneral`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-infopago"></a>
##### `PUT /Contratos/{id}/InfoPago`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-infocontratacion"></a>
##### `PUT /Contratos/{id}/InfoContratacion`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoEscrituraDto](#modelo-contratoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-dardebaja"></a>
##### `PUT /Contratos/{id}/DarDeBaja`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-contratosdesglose"></a>
#### ContratosDesglose

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Contratos/{id}/Desglose`](#ep-delete-contratos-id-desglose) |  |
| `POST` | [`Contratos/Desglose/Calcular/{idEmpleado}`](#ep-post-contratos-desglose-calcular-idempleado) | [SueldoDesgloseDto](#modelo-sueldodesglosedto) |
| `POST` | [`Contratos/{id}/Desglose`](#ep-post-contratos-id-desglose) | [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto) |
| `PUT` | [`Contratos/{id}/Desglose`](#ep-put-contratos-id-desglose) | [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto) |
| `PUT` | [`Contratos/{id}/Desglose/SalarioDiarioAdicional`](#ep-put-contratos-id-desglose-salariodiarioadicional) | [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto) |

<a id="ep-delete-contratos-id-desglose"></a>
##### `DELETE /Contratos/{id}/Desglose`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-contratos-desglose-calcular-idempleado"></a>
##### `POST /Contratos/Desglose/Calcular/{idEmpleado}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpleado` | ruta | integer | Sí |  |

**Body:** [SueldoDesgloseDto](#modelo-sueldodesglosedto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-contratos-id-desglose"></a>
##### `POST /Contratos/{id}/Desglose`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-desglose"></a>
##### `PUT /Contratos/{id}/Desglose`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-desglose-salariodiarioadicional"></a>
##### `PUT /Contratos/{id}/Desglose/SalarioDiarioAdicional`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-contratosretencionesexternas"></a>
#### ContratosRetencionesExternas

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Contratos/TiposRetencion`](#ep-get-contratos-tiposretencion) |  |
| `GET` | [`Contratos/RetencionesExternasEmpleado/{id}`](#ep-get-contratos-retencionesexternasempleado-id) |  |
| `POST` | [`Contratos/{id}/RetencionesExternas`](#ep-post-contratos-id-retencionesexternas) | [ContratoRetencionExternaEscrituraDto](#modelo-contratoretencionexternaescrituradto) |
| `POST` | [`Contratos/{id}/RetencionesExternasEmpleado`](#ep-post-contratos-id-retencionesexternasempleado) | [RetencionExternaEmpleadoEscrituraDto](#modelo-retencionexternaempleadoescrituradto) |
| `PUT` | [`Contratos/{id}/RetencionesExternas`](#ep-put-contratos-id-retencionesexternas) | [ContratoRetencionExternaEscrituraDto](#modelo-contratoretencionexternaescrituradto) |

<a id="ep-get-contratos-tiposretencion"></a>
##### `GET /Contratos/TiposRetencion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-retencionesexternasempleado-id"></a>
##### `GET /Contratos/RetencionesExternasEmpleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-contratos-id-retencionesexternas"></a>
##### `POST /Contratos/{id}/RetencionesExternas`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoRetencionExternaEscrituraDto](#modelo-contratoretencionexternaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-contratos-id-retencionesexternasempleado"></a>
##### `POST /Contratos/{id}/RetencionesExternasEmpleado`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [RetencionExternaEmpleadoEscrituraDto](#modelo-retencionexternaempleadoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-contratos-id-retencionesexternas"></a>
##### `PUT /Contratos/{id}/RetencionesExternas`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [ContratoRetencionExternaEscrituraDto](#modelo-contratoretencionexternaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-contratostipoaplicacionbono"></a>
#### ContratosTipoAplicacionBono

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Contratos/TipoAplicacionBono`](#ep-get-contratos-tipoaplicacionbono) |  |
| `GET` | [`Contratos/TipoAplicacionBono/{id}`](#ep-get-contratos-tipoaplicacionbono-id) |  |

<a id="ep-get-contratos-tipoaplicacionbono"></a>
##### `GET /Contratos/TipoAplicacionBono`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-tipoaplicacionbono-id"></a>
##### `GET /Contratos/TipoAplicacionBono/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-contratostipos"></a>
#### ContratosTipos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Contratos/Tipos`](#ep-get-contratos-tipos) |  |
| `GET` | [`Contratos/Tipos/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-contratos-tipos-paged) |  |
| `GET` | [`Contratos/Tipos/{id}`](#ep-get-contratos-tipos-id) |  |
| `GET` | [`Contratos/Tipos?codigo={codigo}`](#ep-get-contratos-tipos-2) |  |

<a id="ep-get-contratos-tipos"></a>
##### `GET /Contratos/Tipos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-tipos-paged"></a>
##### `GET /Contratos/Tipos/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-tipos-id"></a>
##### `GET /Contratos/Tipos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-contratos-tipos-2"></a>
##### `GET /Contratos/Tipos?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-n-mina"></a>
### Nómina

Controladores: [Nomina](#ctrl-nomina), [NominaCalculos](#ctrl-nominacalculos), [NominaCatalogo](#ctrl-nominacatalogo), [NominaExtraordinaria](#ctrl-nominaextraordinaria), [NominaIncidenciaExtraordinaria](#ctrl-nominaincidenciaextraordinaria), [NominaIncidenciaProy](#ctrl-nominaincidenciaproy), [NominaIncidenciaProyDemo](#ctrl-nominaincidenciaproydemo), [NominaIncidenciaPtu](#ctrl-nominaincidenciaptu), [NominaIncidencias](#ctrl-nominaincidencias), [NominaIncidenciasMultiplesCentrosCostos](#ctrl-nominaincidenciasmultiplescentroscostos), [NominaIncidenciasPerDed](#ctrl-nominaincidenciasperded), [NominaIncidenciasPerDedDesglosado](#ctrl-nominaincidenciasperdeddesglosado), [NominaParametros](#ctrl-nominaparametros), [NominaPtu](#ctrl-nominaptu), [NominaRecibos](#ctrl-nominarecibos), [NominaSdi](#ctrl-nominasdi), [NominaXml](#ctrl-nominaxml)

<a id="ctrl-nomina"></a>
#### Nomina

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Paged?EmpresaId={EmpresaId}&NominaCatalogoId={NominaCatalogoId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-paged) |  |
| `GET` | [`Nomina/Open/{idEmpresa}/{nominaCatalogo}`](#ep-get-nomina-open-idempresa-nominacatalogo) |  |
| `GET` | [`Nomina/Open/{idEmpresa}`](#ep-get-nomina-open-idempresa) ✅ |  |
| `GET` | [`Nomina/Open`](#ep-get-nomina-open) |  |
| `GET` | [`Nomina/Empresa/{id}`](#ep-get-nomina-empresa-id) |  |
| `GET` | [`Nomina/NominaCatalogo/{id}`](#ep-get-nomina-nominacatalogo-id) |  |
| `GET` | [`Nomina/Configuracion/Empresa/{id}`](#ep-get-nomina-configuracion-empresa-id) |  |
| `GET` | [`Nomina/Configuracion/{id}`](#ep-get-nomina-configuracion-id) |  |
| `GET` | [`Nomina`](#ep-get-nomina) |  |
| `GET` | [`Nomina/{id}`](#ep-get-nomina-id) |  |
| `GET` | [`Nomina?fechaInicio={fechaInicio}`](#ep-get-nomina-2) |  |
| `POST` | [`Nomina`](#ep-post-nomina) | [NominaEscrituraDto](#modelo-nominaescrituradto) |
| `PUT` | [`Nomina/{id}/Cerrar`](#ep-put-nomina-id-cerrar) |  |
| `PUT` | [`Nomina/{id}/CargarIncidencias?corporativoId={corporativoId}`](#ep-put-nomina-id-cargarincidencias) |  |
| `PUT` | [`Nomina/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`](#ep-put-nomina-id-cargarincidenciasanteriores) | Collection of [NominaIncidenciaDto](#modelo-nominaincidenciadto) |

<a id="ep-get-nomina-paged"></a>
##### `GET /Nomina/Paged?EmpresaId={EmpresaId}&NominaCatalogoId={NominaCatalogoId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `NominaCatalogoId` | query | integer | No |  |
| `EstatusId` | query | [EstatusEnum](#modelo-estatusenum) | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-open-idempresa-nominacatalogo"></a>
##### `GET /Nomina/Open/{idEmpresa}/{nominaCatalogo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | ruta | integer | Sí |  |
| `nominaCatalogo` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-open-idempresa"></a>
##### `GET /Nomina/Open/{idEmpresa}` ✅

Lo usa la app: `AsistenciaDataSourceImpl.getNominasAbiertas`.

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-open"></a>
##### `GET /Nomina/Open`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-empresa-id"></a>
##### `GET /Nomina/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-nominacatalogo-id"></a>
##### `GET /Nomina/NominaCatalogo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-configuracion-empresa-id"></a>
##### `GET /Nomina/Configuracion/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-configuracion-id"></a>
##### `GET /Nomina/Configuracion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina"></a>
##### `GET /Nomina`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id"></a>
##### `GET /Nomina/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-2"></a>
##### `GET /Nomina?fechaInicio={fechaInicio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `fechaInicio` | query | date | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina"></a>
##### `POST /Nomina`

**Body:** [NominaEscrituraDto](#modelo-nominaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-id-cerrar"></a>
##### `PUT /Nomina/{id}/Cerrar`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-id-cargarincidencias"></a>
##### `PUT /Nomina/{id}/CargarIncidencias?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-id-cargarincidenciasanteriores"></a>
##### `PUT /Nomina/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaDto](#modelo-nominaincidenciadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominacalculos"></a>
#### NominaCalculos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Calculos/Sdi/Empleado/{id}`](#ep-get-nomina-calculos-sdi-empleado-id) |  |
| `GET` | [`Nomina/Calculos/Pd/{idPd}/Incidencia/{id}`](#ep-get-nomina-calculos-pd-idpd-incidencia-id) |  |

<a id="ep-get-nomina-calculos-sdi-empleado-id"></a>
##### `GET /Nomina/Calculos/Sdi/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-calculos-pd-idpd-incidencia-id"></a>
##### `GET /Nomina/Calculos/Pd/{idPd}/Incidencia/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idPd` | ruta | integer | Sí |  |
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominacatalogo"></a>
#### NominaCatalogo

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Catalogo/{id}`](#ep-delete-nomina-catalogo-id) |  |
| `GET` | [`Nomina/Catalogo`](#ep-get-nomina-catalogo) |  |
| `GET` | [`Nomina/Catalogo/{id}`](#ep-get-nomina-catalogo-id) |  |
| `GET` | [`Nomina/Catalogo/Empresa/{empresaId}`](#ep-get-nomina-catalogo-empresa-empresaid) |  |
| `POST` | [`Nomina/Catalogo`](#ep-post-nomina-catalogo) | [NominaCatalogoEscrituraDto](#modelo-nominacatalogoescrituradto) |
| `PUT` | [`Nomina/Catalogo/{id}`](#ep-put-nomina-catalogo-id) | [NominaCatalogoEscrituraDto](#modelo-nominacatalogoescrituradto) |

<a id="ep-delete-nomina-catalogo-id"></a>
##### `DELETE /Nomina/Catalogo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-catalogo"></a>
##### `GET /Nomina/Catalogo`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-catalogo-id"></a>
##### `GET /Nomina/Catalogo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-catalogo-empresa-empresaid"></a>
##### `GET /Nomina/Catalogo/Empresa/{empresaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-catalogo"></a>
##### `POST /Nomina/Catalogo`

**Body:** [NominaCatalogoEscrituraDto](#modelo-nominacatalogoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-catalogo-id"></a>
##### `PUT /Nomina/Catalogo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [NominaCatalogoEscrituraDto](#modelo-nominacatalogoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaextraordinaria"></a>
#### NominaExtraordinaria

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Extraordinaria`](#ep-get-nomina-extraordinaria) |  |
| `GET` | [`Nomina/Extraordinaria/{id}`](#ep-get-nomina-extraordinaria-id) |  |
| `GET` | [`Nomina/Extraordinaria/{fechaInicio}`](#ep-get-nomina-extraordinaria-fechainicio) |  |
| `GET` | [`Nomina/Extraordinaria/Paged?EmpresaId={EmpresaId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-extraordinaria-paged) |  |
| `GET` | [`Nomina/Extraordinaria/Open/{idEmpresa}`](#ep-get-nomina-extraordinaria-open-idempresa) |  |
| `GET` | [`Nomina/Extraordinaria/Open`](#ep-get-nomina-extraordinaria-open) |  |
| `GET` | [`Nomina/Extraordinaria/Empresa/{id}`](#ep-get-nomina-extraordinaria-empresa-id) |  |
| `POST` | [`Nomina/Extraordinaria`](#ep-post-nomina-extraordinaria) | [NominaExtraordinariaEscrituraDto](#modelo-nominaextraordinariaescrituradto) |
| `PUT` | [`Nomina/Extraordinaria/{id}/Cerrar`](#ep-put-nomina-extraordinaria-id-cerrar) |  |
| `PUT` | [`Nomina/Extraordinaria/{id}/CargarIncidencias?corporativoId={corporativoId}`](#ep-put-nomina-extraordinaria-id-cargarincidencias) |  |
| `PUT` | [`Nomina/Extraordinaria/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`](#ep-put-nomina-extraordinaria-id-cargarincidenciasanteriores) | Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto) |
| `PUT` | [`Nomina/Extraordinaria/{id}/CargarAguinaldo/corporativo/{corporativoId}`](#ep-put-nomina-extraordinaria-id-cargaraguinaldo-corporativo-corporativoid) | Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto) |
| `PUT` | [`Nomina/Extraordinaria/{id}/CargarIsr/corporativo/{corporativoId}`](#ep-put-nomina-extraordinaria-id-cargarisr-corporativo-corporativoid) | Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto) |

<a id="ep-get-nomina-extraordinaria"></a>
##### `GET /Nomina/Extraordinaria`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-id"></a>
##### `GET /Nomina/Extraordinaria/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-fechainicio"></a>
##### `GET /Nomina/Extraordinaria/{fechaInicio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `fechaInicio` | ruta | date | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-paged"></a>
##### `GET /Nomina/Extraordinaria/Paged?EmpresaId={EmpresaId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `EstatusId` | query | [EstatusEnum](#modelo-estatusenum) | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-open-idempresa"></a>
##### `GET /Nomina/Extraordinaria/Open/{idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-open"></a>
##### `GET /Nomina/Extraordinaria/Open`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-extraordinaria-empresa-id"></a>
##### `GET /Nomina/Extraordinaria/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-extraordinaria"></a>
##### `POST /Nomina/Extraordinaria`

**Body:** [NominaExtraordinariaEscrituraDto](#modelo-nominaextraordinariaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-extraordinaria-id-cerrar"></a>
##### `PUT /Nomina/Extraordinaria/{id}/Cerrar`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-extraordinaria-id-cargarincidencias"></a>
##### `PUT /Nomina/Extraordinaria/{id}/CargarIncidencias?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-extraordinaria-id-cargarincidenciasanteriores"></a>
##### `PUT /Nomina/Extraordinaria/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-extraordinaria-id-cargaraguinaldo-corporativo-corporativoid"></a>
##### `PUT /Nomina/Extraordinaria/{id}/CargarAguinaldo/corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-extraordinaria-id-cargarisr-corporativo-corporativoid"></a>
##### `PUT /Nomina/Extraordinaria/{id}/CargarIsr/corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciaextraordinaria"></a>
#### NominaIncidenciaExtraordinaria

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Incidencias/Extraordinarias/{id}`](#ep-delete-nomina-incidencias-extraordinarias-id) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias`](#ep-get-nomina-incidencias-extraordinarias) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/{id}`](#ep-get-nomina-incidencias-extraordinarias-id) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-incidencias-extraordinarias-paged) |  |
| `GET` | [`Nomina/{id}/Incidencias/Extraordinarias`](#ep-get-nomina-id-incidencias-extraordinarias) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/Empleado/{id}`](#ep-get-nomina-incidencias-extraordinarias-empleado-id) |  |
| `GET` | [`Nomina/{nomina}/Incidencias/Extraordinarias/Empleado/{empleado}`](#ep-get-nomina-nomina-incidencias-extraordinarias-empleado-empleado) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/Empresa/{id}`](#ep-get-nomina-incidencias-extraordinarias-empresa-id) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/Sucursal/{id}`](#ep-get-nomina-incidencias-extraordinarias-sucursal-id) |  |
| `GET` | [`Nomina/Incidencias/Extraordinarias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-nomina-incidencias-extraordinarias-analisis) |  |
| `POST` | [`Nomina/Incidencias/Extraordinarias/{corporativoId}`](#ep-post-nomina-incidencias-extraordinarias-corporativoid) | [NominaIncidenciaExtraordinariaEscrituraDto](#modelo-nominaincidenciaextraordinariaescrituradto) |
| `PUT` | [`Nomina/Incidencias/Extraordinarias/Recibo`](#ep-put-nomina-incidencias-extraordinarias-recibo) | [NominaIncidenciaExtraordinariaEscrituraDto](#modelo-nominaincidenciaextraordinariaescrituradto) |

<a id="ep-delete-nomina-incidencias-extraordinarias-id"></a>
##### `DELETE /Nomina/Incidencias/Extraordinarias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias"></a>
##### `GET /Nomina/Incidencias/Extraordinarias`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-id"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-paged"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `NominaId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-incidencias-extraordinarias"></a>
##### `GET /Nomina/{id}/Incidencias/Extraordinarias`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-empleado-id"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-nomina-incidencias-extraordinarias-empleado-empleado"></a>
##### `GET /Nomina/{nomina}/Incidencias/Extraordinarias/Empleado/{empleado}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nomina` | ruta | integer | Sí |  |
| `empleado` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-empresa-id"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-sucursal-id"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/Sucursal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-extraordinarias-analisis"></a>
##### `GET /Nomina/Incidencias/Extraordinarias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-incidencias-extraordinarias-corporativoid"></a>
##### `POST /Nomina/Incidencias/Extraordinarias/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Body:** [NominaIncidenciaExtraordinariaEscrituraDto](#modelo-nominaincidenciaextraordinariaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-extraordinarias-recibo"></a>
##### `PUT /Nomina/Incidencias/Extraordinarias/Recibo`

**Body:** [NominaIncidenciaExtraordinariaEscrituraDto](#modelo-nominaincidenciaextraordinariaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciaproy"></a>
#### NominaIncidenciaProy

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`NominaIncidenciaProy/{id}`](#ep-delete-nominaincidenciaproy-id) |  |
| `GET` | [`NominaIncidenciaProy/Empresa/{empresaRFC}/{nominaId}/{sucursal}`](#ep-get-nominaincidenciaproy-empresa-empresarfc-nominaid-sucursal) |  |
| `GET` | [`NominaIncidenciaProy/{id}`](#ep-get-nominaincidenciaproy-id) |  |
| `POST` | [`NominaIncidenciaProy`](#ep-post-nominaincidenciaproy) | [NominaIncidenciaProyEscrituraDto](#modelo-nominaincidenciaproyescrituradto) |

<a id="ep-delete-nominaincidenciaproy-id"></a>
##### `DELETE /NominaIncidenciaProy/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nominaincidenciaproy-empresa-empresarfc-nominaid-sucursal"></a>
##### `GET /NominaIncidenciaProy/Empresa/{empresaRFC}/{nominaId}/{sucursal}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaRFC` | ruta | string | Sí |  |
| `nominaId` | ruta | integer | Sí |  |
| `sucursal` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nominaincidenciaproy-id"></a>
##### `GET /NominaIncidenciaProy/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nominaincidenciaproy"></a>
##### `POST /NominaIncidenciaProy`

**Body:** [NominaIncidenciaProyEscrituraDto](#modelo-nominaincidenciaproyescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciaproydemo"></a>
#### NominaIncidenciaProyDemo

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`NominaIncidenciaProyDemo/{id}`](#ep-delete-nominaincidenciaproydemo-id) |  |
| `GET` | [`NominaIncidenciaProyDemo/Empresa/{empresaRFC}/{nominaId}/{sucursal}`](#ep-get-nominaincidenciaproydemo-empresa-empresarfc-nominaid-sucursal) |  |
| `GET` | [`NominaIncidenciaProyDemo/{id}`](#ep-get-nominaincidenciaproydemo-id) |  |
| `POST` | [`NominaIncidenciaProyDemo`](#ep-post-nominaincidenciaproydemo) | [NominaIncidenciaProyEscrituraDto](#modelo-nominaincidenciaproyescrituradto) |

<a id="ep-delete-nominaincidenciaproydemo-id"></a>
##### `DELETE /NominaIncidenciaProyDemo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nominaincidenciaproydemo-empresa-empresarfc-nominaid-sucursal"></a>
##### `GET /NominaIncidenciaProyDemo/Empresa/{empresaRFC}/{nominaId}/{sucursal}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaRFC` | ruta | string | Sí |  |
| `nominaId` | ruta | integer | Sí |  |
| `sucursal` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nominaincidenciaproydemo-id"></a>
##### `GET /NominaIncidenciaProyDemo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nominaincidenciaproydemo"></a>
##### `POST /NominaIncidenciaProyDemo`

**Body:** [NominaIncidenciaProyEscrituraDto](#modelo-nominaincidenciaproyescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciaptu"></a>
#### NominaIncidenciaPtu

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Incidencias/Ptus/{id}`](#ep-delete-nomina-incidencias-ptus-id) |  |
| `GET` | [`Nomina/Incidencias/Ptus`](#ep-get-nomina-incidencias-ptus) |  |
| `GET` | [`Nomina/Incidencias/Ptus/{id}`](#ep-get-nomina-incidencias-ptus-id) |  |
| `GET` | [`Nomina/Incidencias/Ptus/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-incidencias-ptus-paged) |  |
| `GET` | [`Nomina/{id}/Incidencias/Ptus`](#ep-get-nomina-id-incidencias-ptus) |  |
| `GET` | [`Nomina/Incidencias/Ptus/Empleado/{id}`](#ep-get-nomina-incidencias-ptus-empleado-id) |  |
| `GET` | [`Nomina/{nomina}/Incidencias/Ptus/Empleado/{empleado}`](#ep-get-nomina-nomina-incidencias-ptus-empleado-empleado) |  |
| `GET` | [`Nomina/Incidencias/Ptus/Empresa/{id}`](#ep-get-nomina-incidencias-ptus-empresa-id) |  |
| `GET` | [`Nomina/Incidencias/Ptus/Sucursal/{id}`](#ep-get-nomina-incidencias-ptus-sucursal-id) |  |
| `GET` | [`Nomina/Incidencias/Ptus/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-nomina-incidencias-ptus-analisis) |  |
| `POST` | [`Nomina/Incidencias/Ptus/{corporativoId}`](#ep-post-nomina-incidencias-ptus-corporativoid) | [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto) |
| `PUT` | [`Nomina/Incidencias/Ptus/{id}?calcular={calcular}&corporativoId={corporativoId}`](#ep-put-nomina-incidencias-ptus-id) | [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto) |
| `PUT` | [`Nomina/Incidencias/Ptus/Recibo`](#ep-put-nomina-incidencias-ptus-recibo) | [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto) |

<a id="ep-delete-nomina-incidencias-ptus-id"></a>
##### `DELETE /Nomina/Incidencias/Ptus/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus"></a>
##### `GET /Nomina/Incidencias/Ptus`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-id"></a>
##### `GET /Nomina/Incidencias/Ptus/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-paged"></a>
##### `GET /Nomina/Incidencias/Ptus/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `NominaId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-incidencias-ptus"></a>
##### `GET /Nomina/{id}/Incidencias/Ptus`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-empleado-id"></a>
##### `GET /Nomina/Incidencias/Ptus/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-nomina-incidencias-ptus-empleado-empleado"></a>
##### `GET /Nomina/{nomina}/Incidencias/Ptus/Empleado/{empleado}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nomina` | ruta | integer | Sí |  |
| `empleado` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-empresa-id"></a>
##### `GET /Nomina/Incidencias/Ptus/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-sucursal-id"></a>
##### `GET /Nomina/Incidencias/Ptus/Sucursal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-ptus-analisis"></a>
##### `GET /Nomina/Incidencias/Ptus/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-incidencias-ptus-corporativoid"></a>
##### `POST /Nomina/Incidencias/Ptus/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Body:** [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-ptus-id"></a>
##### `PUT /Nomina/Incidencias/Ptus/{id}?calcular={calcular}&corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `calcular` | query | boolean | No | Default value is True |
| `corporativoId` | query | integer | No | Default value is 0 |

**Body:** [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-ptus-recibo"></a>
##### `PUT /Nomina/Incidencias/Ptus/Recibo`

**Body:** [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidencias"></a>
#### NominaIncidencias

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Incidencias/{id}`](#ep-delete-nomina-incidencias-id) |  |
| `GET` | [`Nomina/Incidencias`](#ep-get-nomina-incidencias) |  |
| `GET` | [`Nomina/Incidencias/{id}`](#ep-get-nomina-incidencias-id) |  |
| `GET` | [`Nomina/Incidencias/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-incidencias-paged) |  |
| `GET` | [`Nomina/{id}/Incidencias`](#ep-get-nomina-id-incidencias) |  |
| `GET` | [`Nomina/Incidencias/Empleado/{id}`](#ep-get-nomina-incidencias-empleado-id) |  |
| `GET` | [`Nomina/{nomina}/Incidencias/Empleado/{empleado}`](#ep-get-nomina-nomina-incidencias-empleado-empleado) |  |
| `GET` | [`Nomina/Incidencias/Empresa/{id}`](#ep-get-nomina-incidencias-empresa-id) |  |
| `GET` | [`Nomina/Incidencias/Sucursal/{id}`](#ep-get-nomina-incidencias-sucursal-id) |  |
| `GET` | [`Nomina/Incidencias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-nomina-incidencias-analisis) |  |
| `POST` | [`Nomina/Incidencias/{corporativoId}`](#ep-post-nomina-incidencias-corporativoid) | [NominaIncidenciaEscrituraDto](#modelo-nominaincidenciaescrituradto) |
| `PUT` | [`Nomina/Incidencias/{id}?calcular={calcular}&corporativoId={corporativoId}`](#ep-put-nomina-incidencias-id) | [NominaIncidenciaEscrituraDto](#modelo-nominaincidenciaescrituradto) |

<a id="ep-delete-nomina-incidencias-id"></a>
##### `DELETE /Nomina/Incidencias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias"></a>
##### `GET /Nomina/Incidencias`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-id"></a>
##### `GET /Nomina/Incidencias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-paged"></a>
##### `GET /Nomina/Incidencias/Paged?NominaId={NominaId}&EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `NominaId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-incidencias"></a>
##### `GET /Nomina/{id}/Incidencias`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-empleado-id"></a>
##### `GET /Nomina/Incidencias/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-nomina-incidencias-empleado-empleado"></a>
##### `GET /Nomina/{nomina}/Incidencias/Empleado/{empleado}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nomina` | ruta | integer | Sí |  |
| `empleado` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-empresa-id"></a>
##### `GET /Nomina/Incidencias/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-sucursal-id"></a>
##### `GET /Nomina/Incidencias/Sucursal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-analisis"></a>
##### `GET /Nomina/Incidencias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-incidencias-corporativoid"></a>
##### `POST /Nomina/Incidencias/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Body:** [NominaIncidenciaEscrituraDto](#modelo-nominaincidenciaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-id"></a>
##### `PUT /Nomina/Incidencias/{id}?calcular={calcular}&corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `calcular` | query | boolean | No | Default value is True |
| `corporativoId` | query | integer | No | Default value is 0 |

**Body:** [NominaIncidenciaEscrituraDto](#modelo-nominaincidenciaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciasmultiplescentroscostos"></a>
#### NominaIncidenciasMultiplesCentrosCostos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Incidencias/MultipleCentroCosto/ReportePercepciones?NominaId={NominaId}&SucursalId={SucursalId}&EmpleadoId={EmpleadoId}&EmpresaId={EmpresaId}`](#ep-get-nomina-incidencias-multiplecentrocosto-reportepercepciones) |  |
| `GET` | [`Nomina/Incidencias/MultipleCentroCosto`](#ep-get-nomina-incidencias-multiplecentrocosto) |  |
| `GET` | [`Nomina/Incidencias/MultipleCentroCosto/{id}`](#ep-get-nomina-incidencias-multiplecentrocosto-id) |  |
| `GET` | [`Nomina/Incidencias/{id}/MultipleCentroCosto`](#ep-get-nomina-incidencias-id-multiplecentrocosto) |  |
| `GET` | [`Nomina/Incidencias/MultipleCentroCosto/Sucursal/{id}`](#ep-get-nomina-incidencias-multiplecentrocosto-sucursal-id) |  |
| `POST` | [`Nomina/Incidencias/{id}/MultipleCentroCosto`](#ep-post-nomina-incidencias-id-multiplecentrocosto) | Collection of [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto) |
| `PUT` | [`Nomina/Incidencias/{id}/MultipleCentroCosto`](#ep-put-nomina-incidencias-id-multiplecentrocosto) | [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto) |
| `PUT` | [`Nomina/Incidencias/{id}/ListaMultipleCentroCosto`](#ep-put-nomina-incidencias-id-listamultiplecentrocosto) | Collection of [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto) |

<a id="ep-get-nomina-incidencias-multiplecentrocosto-reportepercepciones"></a>
##### `GET /Nomina/Incidencias/MultipleCentroCosto/ReportePercepciones?NominaId={NominaId}&SucursalId={SucursalId}&EmpleadoId={EmpleadoId}&EmpresaId={EmpresaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `NominaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `EmpleadoId` | query | integer | No |  |
| `EmpresaId` | query | integer | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-multiplecentrocosto"></a>
##### `GET /Nomina/Incidencias/MultipleCentroCosto`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-multiplecentrocosto-id"></a>
##### `GET /Nomina/Incidencias/MultipleCentroCosto/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-id-multiplecentrocosto"></a>
##### `GET /Nomina/Incidencias/{id}/MultipleCentroCosto`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-multiplecentrocosto-sucursal-id"></a>
##### `GET /Nomina/Incidencias/MultipleCentroCosto/Sucursal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-incidencias-id-multiplecentrocosto"></a>
##### `POST /Nomina/Incidencias/{id}/MultipleCentroCosto`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-id-multiplecentrocosto"></a>
##### `PUT /Nomina/Incidencias/{id}/MultipleCentroCosto`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-incidencias-id-listamultiplecentrocosto"></a>
##### `PUT /Nomina/Incidencias/{id}/ListaMultipleCentroCosto`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciasperded"></a>
#### NominaIncidenciasPerDed

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Incidencias/{id}/PerDed/{idpd}?corporativoId={corporativoId}`](#ep-delete-nomina-incidencias-id-perded-idpd) |  |
| `DELETE` | [`Nomina/Incidencias/PerDed/{id}?corporativoId={corporativoId}`](#ep-delete-nomina-incidencias-perded-id) |  |
| `GET` | [`Nomina/Incidencias/{id}/PerDed`](#ep-get-nomina-incidencias-id-perded) |  |
| `GET` | [`Nomina/{id}/Incidencias/PerDed`](#ep-get-nomina-id-incidencias-perded) |  |
| `GET` | [`Nomina/Incidencias/PerDed/Pd/{id}`](#ep-get-nomina-incidencias-perded-pd-id) |  |
| `POST` | [`Nomina/PerDed/Corporativo/{corporativoId}`](#ep-post-nomina-perded-corporativo-corporativoid) | [NominaIncidenciaPdEscrituraDto](#modelo-nominaincidenciapdescrituradto) |
| `PUT` | [`Nomina/PerDed/{id}?corporativoId={corporativoId}`](#ep-put-nomina-perded-id) | [NominaIncidenciaPdEscrituraDto](#modelo-nominaincidenciapdescrituradto) |

<a id="ep-delete-nomina-incidencias-id-perded-idpd"></a>
##### `DELETE /Nomina/Incidencias/{id}/PerDed/{idpd}?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `idpd` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-delete-nomina-incidencias-perded-id"></a>
##### `DELETE /Nomina/Incidencias/PerDed/{id}?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-id-perded"></a>
##### `GET /Nomina/Incidencias/{id}/PerDed`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-incidencias-perded"></a>
##### `GET /Nomina/{id}/Incidencias/PerDed`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-incidencias-perded-pd-id"></a>
##### `GET /Nomina/Incidencias/PerDed/Pd/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-perded-corporativo-corporativoid"></a>
##### `POST /Nomina/PerDed/Corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Body:** [NominaIncidenciaPdEscrituraDto](#modelo-nominaincidenciapdescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-perded-id"></a>
##### `PUT /Nomina/PerDed/{id}?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Body:** [NominaIncidenciaPdEscrituraDto](#modelo-nominaincidenciapdescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaincidenciasperdeddesglosado"></a>
#### NominaIncidenciasPerDedDesglosado

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Incidencias/{id}/PerDedDesglosado`](#ep-get-nomina-incidencias-id-perdeddesglosado) |  |
| `GET` | [`Nomina/{id}/Incidencias/PerDed/Desglosado`](#ep-get-nomina-id-incidencias-perded-desglosado) |  |
| `GET` | [`Nomina/PerDed/Nominas/Desglosado?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-nomina-perded-nominas-desglosado) |  |
| `GET` | [`Nomina/PerDed/Nominas/Desglosado/Paged?EmpresaId={EmpresaId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-perded-nominas-desglosado-paged) |  |

<a id="ep-get-nomina-incidencias-id-perdeddesglosado"></a>
##### `GET /Nomina/Incidencias/{id}/PerDedDesglosado`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-incidencias-perded-desglosado"></a>
##### `GET /Nomina/{id}/Incidencias/PerDed/Desglosado`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-perded-nominas-desglosado"></a>
##### `GET /Nomina/PerDed/Nominas/Desglosado?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-perded-nominas-desglosado-paged"></a>
##### `GET /Nomina/PerDed/Nominas/Desglosado/Paged?EmpresaId={EmpresaId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaparametros"></a>
#### NominaParametros

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Parametros`](#ep-get-nomina-parametros) |  |
| `GET` | [`Nomina/Parametros/{id}`](#ep-get-nomina-parametros-id) |  |
| `GET` | [`Nomina/{id}/Parametros`](#ep-get-nomina-id-parametros) |  |
| `POST` | [`Nomina/Parametros`](#ep-post-nomina-parametros) | [NominaParametrosEscrituraDto](#modelo-nominaparametrosescrituradto) |
| `PUT` | [`Nomina/Parametros/{id}`](#ep-put-nomina-parametros-id) | [NominaParametrosEscrituraDto](#modelo-nominaparametrosescrituradto) |

<a id="ep-get-nomina-parametros"></a>
##### `GET /Nomina/Parametros`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-parametros-id"></a>
##### `GET /Nomina/Parametros/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-id-parametros"></a>
##### `GET /Nomina/{id}/Parametros`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-parametros"></a>
##### `POST /Nomina/Parametros`

**Body:** [NominaParametrosEscrituraDto](#modelo-nominaparametrosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-parametros-id"></a>
##### `PUT /Nomina/Parametros/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Body:** [NominaParametrosEscrituraDto](#modelo-nominaparametrosescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaptu"></a>
#### NominaPtu

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Ptu`](#ep-get-nomina-ptu) |  |
| `GET` | [`Nomina/Ptu/{id}`](#ep-get-nomina-ptu-id) |  |
| `GET` | [`Nomina/Ptu/{fechaInicio}`](#ep-get-nomina-ptu-fechainicio) |  |
| `GET` | [`Nomina/Ptu/Paged?EmpresaId={EmpresaId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-nomina-ptu-paged) |  |
| `GET` | [`Nomina/Ptu/Open/{idEmpresa}`](#ep-get-nomina-ptu-open-idempresa) |  |
| `GET` | [`Nomina/Ptu/Open`](#ep-get-nomina-ptu-open) |  |
| `GET` | [`Nomina/Ptu/Empresa/{id}`](#ep-get-nomina-ptu-empresa-id) |  |
| `POST` | [`Nomina/Ptu`](#ep-post-nomina-ptu) | [NominaPtuEscrituraDto](#modelo-nominaptuescrituradto) |
| `PUT` | [`Nomina/Ptu/{id}/Cerrar`](#ep-put-nomina-ptu-id-cerrar) |  |
| `PUT` | [`Nomina/Ptu/{id}/CargarIncidencias?corporativoId={corporativoId}`](#ep-put-nomina-ptu-id-cargarincidencias) |  |
| `PUT` | [`Nomina/Ptu/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`](#ep-put-nomina-ptu-id-cargarincidenciasanteriores) | Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto) |
| `PUT` | [`Nomina/Ptu/{id}/CargarPtu/corporativo/{corporativoId}`](#ep-put-nomina-ptu-id-cargarptu-corporativo-corporativoid) | Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto) |
| `PUT` | [`Nomina/Ptu/{id}/CargarIsr/corporativo/{corporativoId}`](#ep-put-nomina-ptu-id-cargarisr-corporativo-corporativoid) | Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto) |

<a id="ep-get-nomina-ptu"></a>
##### `GET /Nomina/Ptu`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-id"></a>
##### `GET /Nomina/Ptu/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-fechainicio"></a>
##### `GET /Nomina/Ptu/{fechaInicio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `fechaInicio` | ruta | date | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-paged"></a>
##### `GET /Nomina/Ptu/Paged?EmpresaId={EmpresaId}&EstatusId={EstatusId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `EstatusId` | query | [EstatusEnum](#modelo-estatusenum) | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-open-idempresa"></a>
##### `GET /Nomina/Ptu/Open/{idEmpresa}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpresa` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-open"></a>
##### `GET /Nomina/Ptu/Open`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-ptu-empresa-id"></a>
##### `GET /Nomina/Ptu/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-ptu"></a>
##### `POST /Nomina/Ptu`

**Body:** [NominaPtuEscrituraDto](#modelo-nominaptuescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-ptu-id-cerrar"></a>
##### `PUT /Nomina/Ptu/{id}/Cerrar`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-ptu-id-cargarincidencias"></a>
##### `PUT /Nomina/Ptu/{id}/CargarIncidencias?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-ptu-id-cargarincidenciasanteriores"></a>
##### `PUT /Nomina/Ptu/{id}/CargarIncidenciasAnteriores?corporativoId={corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | query | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-ptu-id-cargarptu-corporativo-corporativoid"></a>
##### `PUT /Nomina/Ptu/{id}/CargarPtu/corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-nomina-ptu-id-cargarisr-corporativo-corporativoid"></a>
##### `PUT /Nomina/Ptu/{id}/CargarIsr/corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `corporativoId` | ruta | integer | Sí |  |

**Body:** Collection of [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominarecibos"></a>
#### NominaRecibos

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Nomina/Recibo/{id}`](#ep-delete-nomina-recibo-id) |  |
| `GET` | [`Nomina/Recibos`](#ep-get-nomina-recibos) |  |
| `GET` | [`Nomina/Recibos/{id}`](#ep-get-nomina-recibos-id) |  |
| `GET` | [`Nomina/Recibos/Incidencia/{incidenciaId}`](#ep-get-nomina-recibos-incidencia-incidenciaid) |  |
| `GET` | [`Nomina/Recibos/Incidencia/Finiquito/{incidenciaId}`](#ep-get-nomina-recibos-incidencia-finiquito-incidenciaid) |  |
| `GET` | [`Nomina/Recibos/Incidencia/Extraordinaria/{incidenciaId}`](#ep-get-nomina-recibos-incidencia-extraordinaria-incidenciaid) |  |
| `GET` | [`Nomina/Recibos/Incidencia/Ptu/{incidenciaId}`](#ep-get-nomina-recibos-incidencia-ptu-incidenciaid) |  |
| `GET` | [`Nomina/Recibos/Empresa/{empresaId}`](#ep-get-nomina-recibos-empresa-empresaid) |  |
| `GET` | [`Nomina/Recibos/Folio/{folio}`](#ep-get-nomina-recibos-folio-folio) |  |
| `GET` | [`Nomina/Recibos/uuid/{uuid}`](#ep-get-nomina-recibos-uuid-uuid) |  |
| `POST` | [`Nomina/Recibo`](#ep-post-nomina-recibo) | [NominaReciboEscrituraDto](#modelo-nominareciboescrituradto) |

<a id="ep-delete-nomina-recibo-id"></a>
##### `DELETE /Nomina/Recibo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos"></a>
##### `GET /Nomina/Recibos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-id"></a>
##### `GET /Nomina/Recibos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-incidencia-incidenciaid"></a>
##### `GET /Nomina/Recibos/Incidencia/{incidenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `incidenciaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-incidencia-finiquito-incidenciaid"></a>
##### `GET /Nomina/Recibos/Incidencia/Finiquito/{incidenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `incidenciaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-incidencia-extraordinaria-incidenciaid"></a>
##### `GET /Nomina/Recibos/Incidencia/Extraordinaria/{incidenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `incidenciaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-incidencia-ptu-incidenciaid"></a>
##### `GET /Nomina/Recibos/Incidencia/Ptu/{incidenciaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `incidenciaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-empresa-empresaid"></a>
##### `GET /Nomina/Recibos/Empresa/{empresaId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-folio-folio"></a>
##### `GET /Nomina/Recibos/Folio/{folio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `folio` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-recibos-uuid-uuid"></a>
##### `GET /Nomina/Recibos/uuid/{uuid}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-recibo"></a>
##### `POST /Nomina/Recibo`

**Body:** [NominaReciboEscrituraDto](#modelo-nominareciboescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominasdi"></a>
#### NominaSdi

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Sdi`](#ep-get-nomina-sdi) |  |
| `GET` | [`Nomina/Sdi/{id}`](#ep-get-nomina-sdi-id) |  |
| `GET` | [`Nomina/Sdi/Empleado/{id}`](#ep-get-nomina-sdi-empleado-id) |  |
| `POST` | [`Nomina/Sdi`](#ep-post-nomina-sdi) | [NominaSdiEscrituraDto](#modelo-nominasdiescrituradto) |

<a id="ep-get-nomina-sdi"></a>
##### `GET /Nomina/Sdi`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-sdi-id"></a>
##### `GET /Nomina/Sdi/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nomina-sdi-empleado-id"></a>
##### `GET /Nomina/Sdi/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-nomina-sdi"></a>
##### `POST /Nomina/Sdi`

**Body:** [NominaSdiEscrituraDto](#modelo-nominasdiescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nominaxml"></a>
#### NominaXml

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Nomina/Xml/Incidencia/{id}`](#ep-get-nomina-xml-incidencia-id) |  |

<a id="ep-get-nomina-xml-incidencia-id"></a>
##### `GET /Nomina/Xml/Incidencia/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-finiquitos-formatos-y-conceptos"></a>
### Finiquitos, formatos y conceptos

Controladores: [AyudaConciliacion](#ctrl-ayudaconciliacion), [Formatos](#ctrl-formatos), [IncidenciasFiniquito](#ctrl-incidenciasfiniquito), [PercepcionesDeducciones](#ctrl-percepcionesdeducciones)

<a id="ctrl-ayudaconciliacion"></a>
#### AyudaConciliacion

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`AyudaConciliacion`](#ep-get-ayudaconciliacion) |  |
| `GET` | [`AyudaConciliacion/{id}`](#ep-get-ayudaconciliacion-id) |  |
| `PUT` | [`AyudaConciliacion`](#ep-put-ayudaconciliacion) | [AyudaConciliacionEscrituraDto](#modelo-ayudaconciliacionescrituradto) |

<a id="ep-get-ayudaconciliacion"></a>
##### `GET /AyudaConciliacion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-ayudaconciliacion-id"></a>
##### `GET /AyudaConciliacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-ayudaconciliacion"></a>
##### `PUT /AyudaConciliacion`

**Body:** [AyudaConciliacionEscrituraDto](#modelo-ayudaconciliacionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-formatos"></a>
#### Formatos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Formatos/NoEnfermedades/Contrato/{id}`](#ep-get-formatos-noenfermedades-contrato-id) |  |
| `GET` | [`Formatos/ContratoIndeterminado/Contrato/{id}`](#ep-get-formatos-contratoindeterminado-contrato-id) |  |
| `GET` | [`Formatos/ContratoDeterminado/Contrato/{id}`](#ep-get-formatos-contratodeterminado-contrato-id) |  |
| `GET` | [`Formatos/ContratoOperadorCarga/Contrato/{id}`](#ep-get-formatos-contratooperadorcarga-contrato-id) |  |
| `GET` | [`Formatos/Confidencialidad/Contrato/{id}`](#ep-get-formatos-confidencialidad-contrato-id) |  |
| `GET` | [`Formatos/DesgloseIsr/Incidencia/{id}`](#ep-get-formatos-desgloseisr-incidencia-id) |  |
| `GET` | [`Formatos/DesgloseImss/Incidencia/{id}`](#ep-get-formatos-desgloseimss-incidencia-id) |  |
| `GET` | [`Formatos/Nomina/{id}`](#ep-get-formatos-nomina-id) |  |
| `GET` | [`Formatos/Analisis/Incidencia?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-formatos-analisis-incidencia) |  |
| `GET` | [`Formatos/Nomina/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-formatos-nomina-analisis) |  |
| `GET` | [`Formatos/Nomina/Analisis/PerDed?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-formatos-nomina-analisis-perded) |  |
| `POST` | [`Formatos/Nomina/Recibo`](#ep-post-formatos-nomina-recibo) | [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto) |
| `POST` | [`Formatos/Nomina/Extraordinaria/Recibo`](#ep-post-formatos-nomina-extraordinaria-recibo) | [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto) |
| `POST` | [`Formatos/Nomina/Ptu/Recibo`](#ep-post-formatos-nomina-ptu-recibo) | [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto) |
| `POST` | [`Formatos/Nomina/Finiquito/Recibo`](#ep-post-formatos-nomina-finiquito-recibo) | [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto) |
| `POST` | [`Formatos/Nomina/PrimaAntiguedad/Recibo`](#ep-post-formatos-nomina-primaantiguedad-recibo) | [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto) |

<a id="ep-get-formatos-noenfermedades-contrato-id"></a>
##### `GET /Formatos/NoEnfermedades/Contrato/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-contratoindeterminado-contrato-id"></a>
##### `GET /Formatos/ContratoIndeterminado/Contrato/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-contratodeterminado-contrato-id"></a>
##### `GET /Formatos/ContratoDeterminado/Contrato/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-contratooperadorcarga-contrato-id"></a>
##### `GET /Formatos/ContratoOperadorCarga/Contrato/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-confidencialidad-contrato-id"></a>
##### `GET /Formatos/Confidencialidad/Contrato/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-desgloseisr-incidencia-id"></a>
##### `GET /Formatos/DesgloseIsr/Incidencia/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-desgloseimss-incidencia-id"></a>
##### `GET /Formatos/DesgloseImss/Incidencia/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-nomina-id"></a>
##### `GET /Formatos/Nomina/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-analisis-incidencia"></a>
##### `GET /Formatos/Analisis/Incidencia?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-nomina-analisis"></a>
##### `GET /Formatos/Nomina/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formatos-nomina-analisis-perded"></a>
##### `GET /Formatos/Nomina/Analisis/PerDed?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-formatos-nomina-recibo"></a>
##### `POST /Formatos/Nomina/Recibo`

**Body:** [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-formatos-nomina-extraordinaria-recibo"></a>
##### `POST /Formatos/Nomina/Extraordinaria/Recibo`

**Body:** [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-formatos-nomina-ptu-recibo"></a>
##### `POST /Formatos/Nomina/Ptu/Recibo`

**Body:** [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-formatos-nomina-finiquito-recibo"></a>
##### `POST /Formatos/Nomina/Finiquito/Recibo`

**Body:** [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-formatos-nomina-primaantiguedad-recibo"></a>
##### `POST /Formatos/Nomina/PrimaAntiguedad/Recibo`

**Body:** [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-incidenciasfiniquito"></a>
#### IncidenciasFiniquito

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`Finiquito/Incidencias/{id}`](#ep-delete-finiquito-incidencias-id) |  |
| `GET` | [`Finiquito/Incidencias`](#ep-get-finiquito-incidencias) |  |
| `GET` | [`Finiquito/Incidencias/{id}`](#ep-get-finiquito-incidencias-id) |  |
| `GET` | [`Finiquito/Incidencias/Paged?EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-finiquito-incidencias-paged) |  |
| `GET` | [`Finiquito/Incidencias/Empleado/{id}`](#ep-get-finiquito-incidencias-empleado-id) |  |
| `GET` | [`Finiquito/Incidencias/Empresa/{id}`](#ep-get-finiquito-incidencias-empresa-id) |  |
| `GET` | [`Finiquito/Incidencias/Sucursal/{id}`](#ep-get-finiquito-incidencias-sucursal-id) |  |
| `GET` | [`Finiquito/Incidencias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`](#ep-get-finiquito-incidencias-analisis) |  |
| `GET` | [`Finiquito/Incidencias/Calculo/{idEmpleado}`](#ep-get-finiquito-incidencias-calculo-idempleado) |  |
| `POST` | [`Finiquito/Incidencias/{corporativoId}`](#ep-post-finiquito-incidencias-corporativoid) | [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto) |
| `POST` | [`IncidenciasFiniquito?fechaBaja={fechaBaja}&fechaIngreso={fechaIngreso}`](#ep-post-incidenciasfiniquito) |  |
| `PUT` | [`Finiquito/Incidencias/Recibo`](#ep-put-finiquito-incidencias-recibo) | [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto) |
| `PUT` | [`Finiquito/Incidencias/Recibo/PrimaAntiguedad`](#ep-put-finiquito-incidencias-recibo-primaantiguedad) | [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto) |

<a id="ep-delete-finiquito-incidencias-id"></a>
##### `DELETE /Finiquito/Incidencias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias"></a>
##### `GET /Finiquito/Incidencias`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-id"></a>
##### `GET /Finiquito/Incidencias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-paged"></a>
##### `GET /Finiquito/Incidencias/Paged?EmpresaId={EmpresaId}&SucursalId={SucursalId}&FechaInicio={FechaInicio}&FechaFin={FechaFin}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `EmpresaId` | query | integer | No |  |
| `SucursalId` | query | integer | No |  |
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-empleado-id"></a>
##### `GET /Finiquito/Incidencias/Empleado/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-empresa-id"></a>
##### `GET /Finiquito/Incidencias/Empresa/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-sucursal-id"></a>
##### `GET /Finiquito/Incidencias/Sucursal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-analisis"></a>
##### `GET /Finiquito/Incidencias/Analisis?empresaId={empresaId}&ini={ini}&fin={fin}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `empresaId` | query | integer | Sí |  |
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-finiquito-incidencias-calculo-idempleado"></a>
##### `GET /Finiquito/Incidencias/Calculo/{idEmpleado}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `idEmpleado` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-finiquito-incidencias-corporativoid"></a>
##### `POST /Finiquito/Incidencias/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Body:** [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-incidenciasfiniquito"></a>
##### `POST /IncidenciasFiniquito?fechaBaja={fechaBaja}&fechaIngreso={fechaIngreso}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `fechaBaja` | query | date | Sí |  |
| `fechaIngreso` | query | date | Sí |  |

**Respuesta:** `integer`

```json
1
```

<a id="ep-put-finiquito-incidencias-recibo"></a>
##### `PUT /Finiquito/Incidencias/Recibo`

**Body:** [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-put-finiquito-incidencias-recibo-primaantiguedad"></a>
##### `PUT /Finiquito/Incidencias/Recibo/PrimaAntiguedad`

**Body:** [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-percepcionesdeducciones"></a>
#### PercepcionesDeducciones

| Método | Ruta | Body |
|---|---|---|
| `DELETE` | [`PercepcionesDeducciones/{id}`](#ep-delete-percepcionesdeducciones-id) |  |
| `GET` | [`PercepcionesDeducciones/Paged?Clave={Clave}&TipoMovimiento={TipoMovimiento}&TipoPercepcion={TipoPercepcion}&SatPercepcionId={SatPercepcionId}&SatDeduccionId={SatDeduccionId}&SatOtroPagoId={SatOtroPagoId}&CorporativoId={CorporativoId}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-percepcionesdeducciones-paged) |  |
| `GET` | [`PercepcionesDeducciones/Clave?clave={clave}`](#ep-get-percepcionesdeducciones-clave) |  |
| `GET` | [`PercepcionesDeducciones/Corporativo/{corporativoId}`](#ep-get-percepcionesdeducciones-corporativo-corporativoid) |  |
| `GET` | [`PercepcionesDeducciones/Movimiento?id={id}`](#ep-get-percepcionesdeducciones-movimiento) |  |
| `GET` | [`PercepcionesDeducciones/Tipos/Movimiento`](#ep-get-percepcionesdeducciones-tipos-movimiento) |  |
| `GET` | [`PercepcionesDeducciones/Percepcion?id={id}`](#ep-get-percepcionesdeducciones-percepcion) |  |
| `GET` | [`PercepcionesDeducciones/Tipos/Percepcion`](#ep-get-percepcionesdeducciones-tipos-percepcion) |  |
| `GET` | [`PercepcionesDeducciones/Sat/Percepcion/{id}`](#ep-get-percepcionesdeducciones-sat-percepcion-id) |  |
| `GET` | [`PercepcionesDeducciones/Sat/Deduccion/{id}`](#ep-get-percepcionesdeducciones-sat-deduccion-id) |  |
| `GET` | [`PercepcionesDeducciones/Sat/OtroPago/{id}`](#ep-get-percepcionesdeducciones-sat-otropago-id) |  |
| `GET` | [`PercepcionesDeducciones`](#ep-get-percepcionesdeducciones) |  |
| `GET` | [`PercepcionesDeducciones/{id}`](#ep-get-percepcionesdeducciones-id) |  |
| `POST` | [`PercepcionesDeducciones`](#ep-post-percepcionesdeducciones) | [PercepcionDeduccionEscrituraDto](#modelo-percepciondeduccionescrituradto) |

<a id="ep-delete-percepcionesdeducciones-id"></a>
##### `DELETE /PercepcionesDeducciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-paged"></a>
##### `GET /PercepcionesDeducciones/Paged?Clave={Clave}&TipoMovimiento={TipoMovimiento}&TipoPercepcion={TipoPercepcion}&SatPercepcionId={SatPercepcionId}&SatDeduccionId={SatDeduccionId}&SatOtroPagoId={SatOtroPagoId}&CorporativoId={CorporativoId}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Clave` | query | string | No |  |
| `TipoMovimiento` | query | [NominaTipoMovimientoEnum](#modelo-nominatipomovimientoenum) | No |  |
| `TipoPercepcion` | query | [TipoPercepcionEnum](#modelo-tipopercepcionenum) | No |  |
| `SatPercepcionId` | query | integer | No |  |
| `SatDeduccionId` | query | integer | No |  |
| `SatOtroPagoId` | query | integer | No |  |
| `CorporativoId` | query | integer | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-clave"></a>
##### `GET /PercepcionesDeducciones/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-corporativo-corporativoid"></a>
##### `GET /PercepcionesDeducciones/Corporativo/{corporativoId}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `corporativoId` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-movimiento"></a>
##### `GET /PercepcionesDeducciones/Movimiento?id={id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-tipos-movimiento"></a>
##### `GET /PercepcionesDeducciones/Tipos/Movimiento`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-percepcion"></a>
##### `GET /PercepcionesDeducciones/Percepcion?id={id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-tipos-percepcion"></a>
##### `GET /PercepcionesDeducciones/Tipos/Percepcion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-sat-percepcion-id"></a>
##### `GET /PercepcionesDeducciones/Sat/Percepcion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-sat-deduccion-id"></a>
##### `GET /PercepcionesDeducciones/Sat/Deduccion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-sat-otropago-id"></a>
##### `GET /PercepcionesDeducciones/Sat/OtroPago/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones"></a>
##### `GET /PercepcionesDeducciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepcionesdeducciones-id"></a>
##### `GET /PercepcionesDeducciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-percepcionesdeducciones"></a>
##### `POST /PercepcionesDeducciones`

**Body:** [PercepcionDeduccionEscrituraDto](#modelo-percepciondeduccionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-cfdi-y-sat"></a>
### CFDI y SAT

Controladores: [BuzonAddControl](#ctrl-buzonaddcontrol), [BuzonCfdi](#ctrl-buzoncfdi), [CertificadosPrueba](#ctrl-certificadosprueba), [SatGo](#ctrl-satgo), [SolicitudCfdi](#ctrl-solicitudcfdi)

<a id="ctrl-buzonaddcontrol"></a>
#### BuzonAddControl

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`BuzonAddControl/RangeDates?ini={ini}&fin={fin}&rfc={rfc}`](#ep-get-buzonaddcontrol-rangedates) |  |
| `GET` | [`BuzonAddControl/RangeDatesClientes?ini={ini}&fin={fin}&rfc={rfc}`](#ep-get-buzonaddcontrol-rangedatesclientes) |  |
| `GET` | [`BuzonAddControl/UUID?uuid={uuid}&rfc={rfc}`](#ep-get-buzonaddcontrol-uuid) |  |
| `GET` | [`BuzonAddControl/ClientesUUID?uuid={uuid}&rfc={rfc}`](#ep-get-buzonaddcontrol-clientesuuid) |  |
| `GET` | [`BuzonAddControl/ValidarExisteEnContabilidad?uuid={uuid}&rfc={rfc}`](#ep-get-buzonaddcontrol-validarexisteencontabilidad) |  |
| `GET` | [`BuzonAddControl/RelacionSatAddControl?id={id}&rfc={rfc}`](#ep-get-buzonaddcontrol-relacionsataddcontrol) |  |
| `GET` | [`BuzonAddControl/RelacionSatAddControl/UUID?uuid={uuid}&rfc={rfc}`](#ep-get-buzonaddcontrol-relacionsataddcontrol-uuid) |  |
| `GET` | [`BuzonAddControl/RelacionSatAddControl/Archivo`](#ep-get-buzonaddcontrol-relacionsataddcontrol-archivo) | [RelacionSatAddControlEscrituraDto](#modelo-relacionsataddcontrolescrituradto) |
| `GET` | [`BuzonAddControl/{id}?rfc={rfc}`](#ep-get-buzonaddcontrol-id) |  |
| `POST` | [`BuzonAddControl/Guardar/{rfc}`](#ep-post-buzonaddcontrol-guardar-rfc) | [BuzonAddControlEscrituraDto](#modelo-buzonaddcontrolescrituradto) |
| `POST` | [`BuzonAddControl/Guardar/RelacionSatAddControl/{rfc}`](#ep-post-buzonaddcontrol-guardar-relacionsataddcontrol-rfc) | [RelacionSatAddControlEscrituraDto](#modelo-relacionsataddcontrolescrituradto) |

<a id="ep-get-buzonaddcontrol-rangedates"></a>
##### `GET /BuzonAddControl/RangeDates?ini={ini}&fin={fin}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-rangedatesclientes"></a>
##### `GET /BuzonAddControl/RangeDatesClientes?ini={ini}&fin={fin}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-uuid"></a>
##### `GET /BuzonAddControl/UUID?uuid={uuid}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-clientesuuid"></a>
##### `GET /BuzonAddControl/ClientesUUID?uuid={uuid}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-validarexisteencontabilidad"></a>
##### `GET /BuzonAddControl/ValidarExisteEnContabilidad?uuid={uuid}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-relacionsataddcontrol"></a>
##### `GET /BuzonAddControl/RelacionSatAddControl?id={id}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | query | integer | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-relacionsataddcontrol-uuid"></a>
##### `GET /BuzonAddControl/RelacionSatAddControl/UUID?uuid={uuid}&rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | query | string | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-relacionsataddcontrol-archivo"></a>
##### `GET /BuzonAddControl/RelacionSatAddControl/Archivo`

**Body:** [RelacionSatAddControlEscrituraDto](#modelo-relacionsataddcontrolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzonaddcontrol-id"></a>
##### `GET /BuzonAddControl/{id}?rfc={rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |
| `rfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-buzonaddcontrol-guardar-rfc"></a>
##### `POST /BuzonAddControl/Guardar/{rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `rfc` | ruta | string | Sí |  |

**Body:** [BuzonAddControlEscrituraDto](#modelo-buzonaddcontrolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-buzonaddcontrol-guardar-relacionsataddcontrol-rfc"></a>
##### `POST /BuzonAddControl/Guardar/RelacionSatAddControl/{rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `rfc` | ruta | string | Sí |  |

**Body:** [RelacionSatAddControlEscrituraDto](#modelo-relacionsataddcontrolescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-buzoncfdi"></a>
#### BuzonCfdi

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`BuzonCFDI/Paged?FechaInicio={FechaInicio}&FechaFin={FechaFin}&TipoComprobante={TipoComprobante}&SolicitanteRFC={SolicitanteRFC}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-buzoncfdi-paged) |  |
| `GET` | [`BuzonCFDI/UUID?uuid={uuid}`](#ep-get-buzoncfdi-uuid) |  |
| `GET` | [`BuzonCFDI/TipoComprobantes`](#ep-get-buzoncfdi-tipocomprobantes) |  |
| `GET` | [`BuzonCFDI/RangeDates?ini={ini}&fin={fin}&solicitanteRfc={solicitanteRfc}`](#ep-get-buzoncfdi-rangedates) |  |
| `GET` | [`BuzonCFDI/ArchivoXML/{id}`](#ep-get-buzoncfdi-archivoxml-id) |  |
| `GET` | [`BuzonCFDI/UUID/ArchivoXML/{uuid}`](#ep-get-buzoncfdi-uuid-archivoxml-uuid) |  |
| `GET` | [`BuzonCfdi/{id}`](#ep-get-buzoncfdi-id) |  |
| `GET` | [`BuzonCfdi`](#ep-get-buzoncfdi) |  |
| `POST` | [`BuzonCfdi`](#ep-post-buzoncfdi) | [BuzonCfdiEscrituraDto](#modelo-buzoncfdiescrituradto) |

<a id="ep-get-buzoncfdi-paged"></a>
##### `GET /BuzonCFDI/Paged?FechaInicio={FechaInicio}&FechaFin={FechaFin}&TipoComprobante={TipoComprobante}&SolicitanteRFC={SolicitanteRFC}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `FechaInicio` | query | date | No |  |
| `FechaFin` | query | date | No |  |
| `TipoComprobante` | query | string | No |  |
| `SolicitanteRFC` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-uuid"></a>
##### `GET /BuzonCFDI/UUID?uuid={uuid}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-tipocomprobantes"></a>
##### `GET /BuzonCFDI/TipoComprobantes`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-rangedates"></a>
##### `GET /BuzonCFDI/RangeDates?ini={ini}&fin={fin}&solicitanteRfc={solicitanteRfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `ini` | query | string | Sí |  |
| `fin` | query | string | Sí |  |
| `solicitanteRfc` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-archivoxml-id"></a>
##### `GET /BuzonCFDI/ArchivoXML/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-uuid-archivoxml-uuid"></a>
##### `GET /BuzonCFDI/UUID/ArchivoXML/{uuid}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `uuid` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi-id"></a>
##### `GET /BuzonCfdi/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-buzoncfdi"></a>
##### `GET /BuzonCfdi`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-buzoncfdi"></a>
##### `POST /BuzonCfdi`

**Body:** [BuzonCfdiEscrituraDto](#modelo-buzoncfdiescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-certificadosprueba"></a>
#### CertificadosPrueba

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`CertificadosPrueba`](#ep-get-certificadosprueba) |  |

<a id="ep-get-certificadosprueba"></a>
##### `GET /CertificadosPrueba`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-satgo"></a>
#### SatGo

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`satgo/descargacdfi?Secret={Secret}&fechaPeticion={fechaPeticion}`](#ep-get-satgo-descargacdfi) | string |

<a id="ep-get-satgo-descargacdfi"></a>
##### `GET /satgo/descargacdfi?Secret={Secret}&fechaPeticion={fechaPeticion}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Secret` | query | string | Sí |  |
| `fechaPeticion` | query | date | Sí |  |

**Body:** string

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-solicitudcfdi"></a>
#### SolicitudCfdi

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`SolicitudCFDI/rfc/{rfc}`](#ep-get-solicitudcfdi-rfc-rfc) |  |
| `GET` | [`SolicitudCFDI/ComplementoXml/{id}`](#ep-get-solicitudcfdi-complementoxml-id) |  |
| `GET` | [`SolicitudCfdi/{id}`](#ep-get-solicitudcfdi-id) |  |
| `POST` | [`SolicitudCFDI/SolicitudValida`](#ep-post-solicitudcfdi-solicitudvalida) | [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto) |
| `POST` | [`SolicitudCFDI/Solicitud`](#ep-post-solicitudcfdi-solicitud) | [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto) |
| `POST` | [`SolicitudCFDI/Descarga`](#ep-post-solicitudcfdi-descarga) | [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto) |
| `POST` | [`SolicitudCFDI/ValidaEstadoCFDI`](#ep-post-solicitudcfdi-validaestadocfdi) | [ConciliadorDto](#modelo-conciliadordto) |

<a id="ep-get-solicitudcfdi-rfc-rfc"></a>
##### `GET /SolicitudCFDI/rfc/{rfc}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `rfc` | ruta | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-solicitudcfdi-complementoxml-id"></a>
##### `GET /SolicitudCFDI/ComplementoXml/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-solicitudcfdi-id"></a>
##### `GET /SolicitudCfdi/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-solicitudcfdi-solicitudvalida"></a>
##### `POST /SolicitudCFDI/SolicitudValida`

**Body:** [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-solicitudcfdi-solicitud"></a>
##### `POST /SolicitudCFDI/Solicitud`

**Body:** [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-solicitudcfdi-descarga"></a>
##### `POST /SolicitudCFDI/Descarga`

**Body:** [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-solicitudcfdi-validaestadocfdi"></a>
##### `POST /SolicitudCFDI/ValidaEstadoCFDI`

**Body:** [ConciliadorDto](#modelo-conciliadordto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-tarifas-y-tablas-de-c-lculo"></a>
### Tarifas y tablas de cálculo

Controladores: [TarifaCuotaObreroPatronal](#ctrl-tarifacuotaobreropatronal), [TarifaFactorIntegracion](#ctrl-tarifafactorintegracion), [TarifaFactorProporcionSeptimoDia](#ctrl-tarifafactorproporcionseptimodia), [TarifaIsrAnual](#ctrl-tarifaisranual), [TarifaIsrMensual](#ctrl-tarifaisrmensual), [TarifaIsrQuincenal](#ctrl-tarifaisrquincenal), [TarifaIsrSemanal](#ctrl-tarifaisrsemanal), [TarifaSalarioMinimo](#ctrl-tarifasalariominimo), [TarifaSubsidioMensual](#ctrl-tarifasubsidiomensual), [TarifaSubsidioQuincenal](#ctrl-tarifasubsidioquincenal), [TarifaSubsidioSemanal](#ctrl-tarifasubsidiosemanal), [TarifaUma](#ctrl-tarifauma), [TarifaUmi](#ctrl-tarifaumi), [Vacaciones](#ctrl-vacaciones)

<a id="ctrl-tarifacuotaobreropatronal"></a>
#### TarifaCuotaObreroPatronal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/CuotaObreroPatronal`](#ep-get-tarifas-cuotaobreropatronal) |  |
| `GET` | [`Tarifas/CuotaObreroPatronal/{id}`](#ep-get-tarifas-cuotaobreropatronal-id) |  |
| `GET` | [`Tarifas/CuotaObreroPatronal/Anio?anio={anio}`](#ep-get-tarifas-cuotaobreropatronal-anio) |  |

<a id="ep-get-tarifas-cuotaobreropatronal"></a>
##### `GET /Tarifas/CuotaObreroPatronal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-cuotaobreropatronal-id"></a>
##### `GET /Tarifas/CuotaObreroPatronal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-cuotaobreropatronal-anio"></a>
##### `GET /Tarifas/CuotaObreroPatronal/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifafactorintegracion"></a>
#### TarifaFactorIntegracion

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/FactorIntegracion`](#ep-get-tarifas-factorintegracion) |  |
| `GET` | [`Tarifas/FactorIntegracion/{id}`](#ep-get-tarifas-factorintegracion-id) |  |
| `GET` | [`Tarifas/FactorIntegracion/Antiguedad?antiguedad={antiguedad}`](#ep-get-tarifas-factorintegracion-antiguedad) |  |
| `POST` | [`Tarifas/FactorIntegracion`](#ep-post-tarifas-factorintegracion) | [TarifaFactorDeIntegracionEscrituraDto](#modelo-tarifafactordeintegracionescrituradto) |

<a id="ep-get-tarifas-factorintegracion"></a>
##### `GET /Tarifas/FactorIntegracion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-factorintegracion-id"></a>
##### `GET /Tarifas/FactorIntegracion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-factorintegracion-antiguedad"></a>
##### `GET /Tarifas/FactorIntegracion/Antiguedad?antiguedad={antiguedad}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `antiguedad` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-factorintegracion"></a>
##### `POST /Tarifas/FactorIntegracion`

**Body:** [TarifaFactorDeIntegracionEscrituraDto](#modelo-tarifafactordeintegracionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifafactorproporcionseptimodia"></a>
#### TarifaFactorProporcionSeptimoDia

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/FactorProporcionSeptimoDia`](#ep-get-tarifas-factorproporcionseptimodia) |  |

<a id="ep-get-tarifas-factorproporcionseptimodia"></a>
##### `GET /Tarifas/FactorProporcionSeptimoDia`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifaisranual"></a>
#### TarifaIsrAnual

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Isr/Anual`](#ep-get-tarifas-isr-anual) |  |
| `GET` | [`Tarifas/Isr/Anual/{id}`](#ep-get-tarifas-isr-anual-id) |  |
| `GET` | [`Tarifas/Isr/Anual/Anio?anio={anio}`](#ep-get-tarifas-isr-anual-anio) |  |
| `GET` | [`Tarifas/Isr/Anual/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-isr-anual-sueldo) |  |
| `POST` | [`Tarifas/Isr/Anual`](#ep-post-tarifas-isr-anual) | [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto) |

<a id="ep-get-tarifas-isr-anual"></a>
##### `GET /Tarifas/Isr/Anual`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-anual-id"></a>
##### `GET /Tarifas/Isr/Anual/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-anual-anio"></a>
##### `GET /Tarifas/Isr/Anual/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-anual-sueldo"></a>
##### `GET /Tarifas/Isr/Anual/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-isr-anual"></a>
##### `POST /Tarifas/Isr/Anual`

**Body:** [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifaisrmensual"></a>
#### TarifaIsrMensual

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Isr/Mensual`](#ep-get-tarifas-isr-mensual) |  |
| `GET` | [`Tarifas/Isr/Mensual/{id}`](#ep-get-tarifas-isr-mensual-id) |  |
| `GET` | [`Tarifas/Isr/Mensual/Anio?anio={anio}`](#ep-get-tarifas-isr-mensual-anio) |  |
| `GET` | [`Tarifas/Isr/Mensual/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-isr-mensual-sueldo) |  |
| `POST` | [`Tarifas/Isr/Mensual`](#ep-post-tarifas-isr-mensual) | [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto) |

<a id="ep-get-tarifas-isr-mensual"></a>
##### `GET /Tarifas/Isr/Mensual`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-mensual-id"></a>
##### `GET /Tarifas/Isr/Mensual/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-mensual-anio"></a>
##### `GET /Tarifas/Isr/Mensual/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-mensual-sueldo"></a>
##### `GET /Tarifas/Isr/Mensual/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-isr-mensual"></a>
##### `POST /Tarifas/Isr/Mensual`

**Body:** [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifaisrquincenal"></a>
#### TarifaIsrQuincenal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Isr/Quincenal`](#ep-get-tarifas-isr-quincenal) |  |
| `GET` | [`Tarifas/Isr/Quincenal/{id}`](#ep-get-tarifas-isr-quincenal-id) |  |
| `GET` | [`Tarifas/Isr/Quincenal/Anio?anio={anio}`](#ep-get-tarifas-isr-quincenal-anio) |  |
| `GET` | [`Tarifas/Isr/Quincenal/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-isr-quincenal-sueldo) |  |
| `POST` | [`Tarifas/Isr/Quincenal`](#ep-post-tarifas-isr-quincenal) | [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto) |

<a id="ep-get-tarifas-isr-quincenal"></a>
##### `GET /Tarifas/Isr/Quincenal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-quincenal-id"></a>
##### `GET /Tarifas/Isr/Quincenal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-quincenal-anio"></a>
##### `GET /Tarifas/Isr/Quincenal/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-quincenal-sueldo"></a>
##### `GET /Tarifas/Isr/Quincenal/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-isr-quincenal"></a>
##### `POST /Tarifas/Isr/Quincenal`

**Body:** [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifaisrsemanal"></a>
#### TarifaIsrSemanal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Isr/Semanal`](#ep-get-tarifas-isr-semanal) |  |
| `GET` | [`Tarifas/Isr/Semanal/{id}`](#ep-get-tarifas-isr-semanal-id) |  |
| `GET` | [`Tarifas/Isr/Semanal/Anio?anio={anio}`](#ep-get-tarifas-isr-semanal-anio) |  |
| `GET` | [`Tarifas/Isr/Semanal/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-isr-semanal-sueldo) |  |
| `POST` | [`Tarifas/Isr/Semanal`](#ep-post-tarifas-isr-semanal) | [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto) |

<a id="ep-get-tarifas-isr-semanal"></a>
##### `GET /Tarifas/Isr/Semanal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-semanal-id"></a>
##### `GET /Tarifas/Isr/Semanal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-semanal-anio"></a>
##### `GET /Tarifas/Isr/Semanal/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-isr-semanal-sueldo"></a>
##### `GET /Tarifas/Isr/Semanal/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-isr-semanal"></a>
##### `POST /Tarifas/Isr/Semanal`

**Body:** [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifasalariominimo"></a>
#### TarifaSalarioMinimo

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/SalarioMinimo`](#ep-get-tarifas-salariominimo) |  |
| `GET` | [`Tarifas/SalarioMinimo/id?id={id}`](#ep-get-tarifas-salariominimo-id) |  |
| `POST` | [`Tarifas/SalarioMinimo`](#ep-post-tarifas-salariominimo) | [TarifaSalarioMinimoEscrituraDto](#modelo-tarifasalariominimoescrituradto) |

<a id="ep-get-tarifas-salariominimo"></a>
##### `GET /Tarifas/SalarioMinimo`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-salariominimo-id"></a>
##### `GET /Tarifas/SalarioMinimo/id?id={id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-salariominimo"></a>
##### `POST /Tarifas/SalarioMinimo`

**Body:** [TarifaSalarioMinimoEscrituraDto](#modelo-tarifasalariominimoescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifasubsidiomensual"></a>
#### TarifaSubsidioMensual

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Subsidio/Mensual`](#ep-get-tarifas-subsidio-mensual) |  |
| `GET` | [`Tarifas/Subsidio/Mensual/{id}`](#ep-get-tarifas-subsidio-mensual-id) |  |
| `GET` | [`Tarifas/Subsidio/Mensual/Anio?anio={anio}`](#ep-get-tarifas-subsidio-mensual-anio) |  |
| `GET` | [`Tarifas/Subsidio/Mensual/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-subsidio-mensual-sueldo) |  |
| `POST` | [`Tarifas/Subsidio/Mensual`](#ep-post-tarifas-subsidio-mensual) | [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto) |

<a id="ep-get-tarifas-subsidio-mensual"></a>
##### `GET /Tarifas/Subsidio/Mensual`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-mensual-id"></a>
##### `GET /Tarifas/Subsidio/Mensual/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-mensual-anio"></a>
##### `GET /Tarifas/Subsidio/Mensual/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-mensual-sueldo"></a>
##### `GET /Tarifas/Subsidio/Mensual/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-subsidio-mensual"></a>
##### `POST /Tarifas/Subsidio/Mensual`

**Body:** [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifasubsidioquincenal"></a>
#### TarifaSubsidioQuincenal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Subsidio/Quincenal`](#ep-get-tarifas-subsidio-quincenal) |  |
| `GET` | [`Tarifas/Subsidio/Quincenal/{id}`](#ep-get-tarifas-subsidio-quincenal-id) |  |
| `GET` | [`Tarifas/Subsidio/Quincenal/Anio?anio={anio}`](#ep-get-tarifas-subsidio-quincenal-anio) |  |
| `GET` | [`Tarifas/Subsidio/Quincenal/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-subsidio-quincenal-sueldo) |  |
| `POST` | [`Tarifas/Subsidio/Quincenal`](#ep-post-tarifas-subsidio-quincenal) | [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto) |

<a id="ep-get-tarifas-subsidio-quincenal"></a>
##### `GET /Tarifas/Subsidio/Quincenal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-quincenal-id"></a>
##### `GET /Tarifas/Subsidio/Quincenal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-quincenal-anio"></a>
##### `GET /Tarifas/Subsidio/Quincenal/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-quincenal-sueldo"></a>
##### `GET /Tarifas/Subsidio/Quincenal/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-subsidio-quincenal"></a>
##### `POST /Tarifas/Subsidio/Quincenal`

**Body:** [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifasubsidiosemanal"></a>
#### TarifaSubsidioSemanal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Subsidio/Semanal`](#ep-get-tarifas-subsidio-semanal) |  |
| `GET` | [`Tarifas/Subsidio/Semanal/{id}`](#ep-get-tarifas-subsidio-semanal-id) |  |
| `GET` | [`Tarifas/Subsidio/Semanal/Anio?anio={anio}`](#ep-get-tarifas-subsidio-semanal-anio) |  |
| `GET` | [`Tarifas/Subsidio/Semanal/Sueldo?sueldo={sueldo}`](#ep-get-tarifas-subsidio-semanal-sueldo) |  |
| `POST` | [`Tarifas/Subsidio/Semanal`](#ep-post-tarifas-subsidio-semanal) | [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto) |

<a id="ep-get-tarifas-subsidio-semanal"></a>
##### `GET /Tarifas/Subsidio/Semanal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-semanal-id"></a>
##### `GET /Tarifas/Subsidio/Semanal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-semanal-anio"></a>
##### `GET /Tarifas/Subsidio/Semanal/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-subsidio-semanal-sueldo"></a>
##### `GET /Tarifas/Subsidio/Semanal/Sueldo?sueldo={sueldo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `sueldo` | query | decimal number | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-subsidio-semanal"></a>
##### `POST /Tarifas/Subsidio/Semanal`

**Body:** [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifauma"></a>
#### TarifaUma

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Uma`](#ep-get-tarifas-uma) |  |
| `GET` | [`Tarifas/Uma/{id}`](#ep-get-tarifas-uma-id) |  |
| `GET` | [`Tarifas/Uma/Anio?anio={anio}`](#ep-get-tarifas-uma-anio) |  |
| `GET` | [`Tarifas/Uma/Anio/{anio}/Corporativo/{idCorporativo}`](#ep-get-tarifas-uma-anio-anio-corporativo-idcorporativo) |  |
| `POST` | [`Tarifas/Uma`](#ep-post-tarifas-uma) | [TarifaUmaEscrituraDto](#modelo-tarifaumaescrituradto) |

<a id="ep-get-tarifas-uma"></a>
##### `GET /Tarifas/Uma`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-uma-id"></a>
##### `GET /Tarifas/Uma/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-uma-anio"></a>
##### `GET /Tarifas/Uma/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-uma-anio-anio-corporativo-idcorporativo"></a>
##### `GET /Tarifas/Uma/Anio/{anio}/Corporativo/{idCorporativo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | ruta | integer | Sí |  |
| `idCorporativo` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-uma"></a>
##### `POST /Tarifas/Uma`

**Body:** [TarifaUmaEscrituraDto](#modelo-tarifaumaescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tarifaumi"></a>
#### TarifaUmi

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Tarifas/Umi`](#ep-get-tarifas-umi) |  |
| `GET` | [`Tarifas/Umi/{id}`](#ep-get-tarifas-umi-id) |  |
| `GET` | [`Tarifas/Umi/Anio?anio={anio}`](#ep-get-tarifas-umi-anio) |  |
| `POST` | [`Tarifas/Umi`](#ep-post-tarifas-umi) | [TarifaUmiEscrituraDto](#modelo-tarifaumiescrituradto) |

<a id="ep-get-tarifas-umi"></a>
##### `GET /Tarifas/Umi`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-umi-id"></a>
##### `GET /Tarifas/Umi/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tarifas-umi-anio"></a>
##### `GET /Tarifas/Umi/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-tarifas-umi"></a>
##### `POST /Tarifas/Umi`

**Body:** [TarifaUmiEscrituraDto](#modelo-tarifaumiescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-vacaciones"></a>
#### Vacaciones

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Vacaciones/{id}`](#ep-get-vacaciones-id) |  |
| `GET` | [`Vacaciones/Anio?anio={anio}`](#ep-get-vacaciones-anio) |  |
| `GET` | [`Vacaciones/Antiguedad?antiguedad={antiguedad}`](#ep-get-vacaciones-antiguedad) |  |
| `GET` | [`Vacaciones`](#ep-get-vacaciones) |  |
| `POST` | [`Vacaciones`](#ep-post-vacaciones) | [VacacionEscrituraDto](#modelo-vacacionescrituradto) |

<a id="ep-get-vacaciones-id"></a>
##### `GET /Vacaciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-vacaciones-anio"></a>
##### `GET /Vacaciones/Anio?anio={anio}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `anio` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-vacaciones-antiguedad"></a>
##### `GET /Vacaciones/Antiguedad?antiguedad={antiguedad}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `antiguedad` | query | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-vacaciones"></a>
##### `GET /Vacaciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-post-vacaciones"></a>
##### `POST /Vacaciones`

**Body:** [VacacionEscrituraDto](#modelo-vacacionescrituradto)

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="area-cat-logos"></a>
### Catálogos

Controladores: [Bancos](#ctrl-bancos), [BaseCotizacion](#ctrl-basecotizacion), [CodigosPostales](#ctrl-codigospostales), [Colonias](#ctrl-colonias), [ControlIncapacidad](#ctrl-controlincapacidad), [Deducciones](#ctrl-deducciones), [EstadoCivil](#ctrl-estadocivil), [Estados](#ctrl-estados), [Estatus](#ctrl-estatus), [FormasPago](#ctrl-formaspago), [Jornadas](#ctrl-jornadas), [Localidades](#ctrl-localidades), [Municipios](#ctrl-municipios), [NivelesEstudio](#ctrl-nivelesestudio), [OtrosPagos](#ctrl-otrospagos), [Paises](#ctrl-paises), [Percepciones](#ctrl-percepciones), [Periodicidad](#ctrl-periodicidad), [Profesiones](#ctrl-profesiones), [RamaIncapacidad](#ctrl-ramaincapacidad), [Regimen](#ctrl-regimen), [RegimenFiscal](#ctrl-regimenfiscal), [Sangre](#ctrl-sangre), [SecuelaConsecuencia](#ctrl-secuelaconsecuencia), [Sexos](#ctrl-sexos), [TipoCausaBaja](#ctrl-tipocausabaja), [TipoDocumentacion](#ctrl-tipodocumentacion), [TipoJornada](#ctrl-tipojornada), [TipoMovimiento](#ctrl-tipomovimiento), [TipoPension](#ctrl-tipopension), [TipoRiesgo](#ctrl-tiporiesgo), [TipoTrabajador](#ctrl-tipotrabajador)

<a id="ctrl-bancos"></a>
#### Bancos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Bancos/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-bancos-paged) |  |
| `GET` | [`Bancos`](#ep-get-bancos) |  |
| `GET` | [`Bancos/{id}`](#ep-get-bancos-id) |  |
| `GET` | [`Bancos?codigo={codigo}`](#ep-get-bancos-2) |  |

<a id="ep-get-bancos-paged"></a>
##### `GET /Bancos/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-bancos"></a>
##### `GET /Bancos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-bancos-id"></a>
##### `GET /Bancos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-bancos-2"></a>
##### `GET /Bancos?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-basecotizacion"></a>
#### BaseCotizacion

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`BaseCotizacion`](#ep-get-basecotizacion) |  |
| `GET` | [`BaseCotizacion/{id}`](#ep-get-basecotizacion-id) |  |
| `GET` | [`BaseCotizacion?nombre={nombre}`](#ep-get-basecotizacion-2) |  |

<a id="ep-get-basecotizacion"></a>
##### `GET /BaseCotizacion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-basecotizacion-id"></a>
##### `GET /BaseCotizacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-basecotizacion-2"></a>
##### `GET /BaseCotizacion?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-codigospostales"></a>
#### CodigosPostales

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`CodigosPostales/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&CodigoMunicipio={CodigoMunicipio}&CodigoLocalidad={CodigoLocalidad}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-codigospostales-paged) |  |
| `GET` | [`CodigosPostales/Municipio?codigo={codigo}`](#ep-get-codigospostales-municipio) |  |
| `GET` | [`CodigosPostales/Localidad?codigo={codigo}`](#ep-get-codigospostales-localidad) |  |
| `GET` | [`CodigosPostales`](#ep-get-codigospostales) |  |
| `GET` | [`CodigosPostales/{id}`](#ep-get-codigospostales-id) |  |
| `GET` | [`CodigosPostales?codigo={codigo}`](#ep-get-codigospostales-2) |  |

<a id="ep-get-codigospostales-paged"></a>
##### `GET /CodigosPostales/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&CodigoMunicipio={CodigoMunicipio}&CodigoLocalidad={CodigoLocalidad}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CodigoPais` | query | string | No |  |
| `CodigoEstado` | query | string | No |  |
| `CodigoMunicipio` | query | string | No |  |
| `CodigoLocalidad` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-codigospostales-municipio"></a>
##### `GET /CodigosPostales/Municipio?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-codigospostales-localidad"></a>
##### `GET /CodigosPostales/Localidad?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-codigospostales"></a>
##### `GET /CodigosPostales`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-codigospostales-id"></a>
##### `GET /CodigosPostales/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-codigospostales-2"></a>
##### `GET /CodigosPostales?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-colonias"></a>
#### Colonias

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Colonias/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&CodigoMunicipio={CodigoMunicipio}&CodigoLocalidad={CodigoLocalidad}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-colonias-paged) |  |
| `GET` | [`Colonias/CodigoPostal?codigo={codigo}`](#ep-get-colonias-codigopostal) |  |
| `GET` | [`Colonias`](#ep-get-colonias) |  |
| `GET` | [`Colonias/{id}`](#ep-get-colonias-id) |  |
| `GET` | [`Colonias?codigo={codigo}`](#ep-get-colonias-2) |  |

<a id="ep-get-colonias-paged"></a>
##### `GET /Colonias/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&CodigoMunicipio={CodigoMunicipio}&CodigoLocalidad={CodigoLocalidad}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CodigoPais` | query | string | No |  |
| `CodigoEstado` | query | string | No |  |
| `CodigoMunicipio` | query | string | No |  |
| `CodigoLocalidad` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-colonias-codigopostal"></a>
##### `GET /Colonias/CodigoPostal?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-colonias"></a>
##### `GET /Colonias`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-colonias-id"></a>
##### `GET /Colonias/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-colonias-2"></a>
##### `GET /Colonias?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-controlincapacidad"></a>
#### ControlIncapacidad

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`ControlIncapacidad/Clave?codigo={codigo}`](#ep-get-controlincapacidad-clave) |  |
| `GET` | [`ControlIncapacidad/Nombre?nombre={nombre}`](#ep-get-controlincapacidad-nombre) |  |
| `GET` | [`ControlIncapacidad`](#ep-get-controlincapacidad) |  |
| `GET` | [`ControlIncapacidad/{id}`](#ep-get-controlincapacidad-id) |  |

<a id="ep-get-controlincapacidad-clave"></a>
##### `GET /ControlIncapacidad/Clave?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-controlincapacidad-nombre"></a>
##### `GET /ControlIncapacidad/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-controlincapacidad"></a>
##### `GET /ControlIncapacidad`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-controlincapacidad-id"></a>
##### `GET /ControlIncapacidad/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-deducciones"></a>
#### Deducciones

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Deducciones/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-deducciones-paged) |  |
| `GET` | [`Deducciones`](#ep-get-deducciones) |  |
| `GET` | [`Deducciones/{id}`](#ep-get-deducciones-id) |  |
| `GET` | [`Deducciones?codigo={codigo}`](#ep-get-deducciones-2) |  |

<a id="ep-get-deducciones-paged"></a>
##### `GET /Deducciones/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-deducciones"></a>
##### `GET /Deducciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-deducciones-id"></a>
##### `GET /Deducciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-deducciones-2"></a>
##### `GET /Deducciones?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-estadocivil"></a>
#### EstadoCivil

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`EstadoCivil`](#ep-get-estadocivil) |  |
| `GET` | [`EstadoCivil/{id}`](#ep-get-estadocivil-id) |  |
| `GET` | [`EstadoCivil?nombre={nombre}`](#ep-get-estadocivil-2) |  |

<a id="ep-get-estadocivil"></a>
##### `GET /EstadoCivil`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estadocivil-id"></a>
##### `GET /EstadoCivil/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estadocivil-2"></a>
##### `GET /EstadoCivil?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-estados"></a>
#### Estados

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Estados/Paged?CodigoPais={CodigoPais}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-estados-paged) |  |
| `GET` | [`Estados/Clave?clave={clave}`](#ep-get-estados-clave) |  |
| `GET` | [`Estados/Pais?codigo={codigo}`](#ep-get-estados-pais) |  |
| `GET` | [`Estados`](#ep-get-estados) |  |
| `GET` | [`Estados/{id}`](#ep-get-estados-id) |  |
| `GET` | [`Estados?codigo={codigo}`](#ep-get-estados-2) |  |

<a id="ep-get-estados-paged"></a>
##### `GET /Estados/Paged?CodigoPais={CodigoPais}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CodigoPais` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estados-clave"></a>
##### `GET /Estados/Clave?clave={clave}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `clave` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estados-pais"></a>
##### `GET /Estados/Pais?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estados"></a>
##### `GET /Estados`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estados-id"></a>
##### `GET /Estados/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estados-2"></a>
##### `GET /Estados?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-estatus"></a>
#### Estatus

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Estatus`](#ep-get-estatus) |  |
| `GET` | [`Estatus/{id}`](#ep-get-estatus-id) |  |
| `GET` | [`Estatus?nombre={nombre}`](#ep-get-estatus-2) |  |

<a id="ep-get-estatus"></a>
##### `GET /Estatus`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estatus-id"></a>
##### `GET /Estatus/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-estatus-2"></a>
##### `GET /Estatus?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-formaspago"></a>
#### FormasPago

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`FormasPago/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-formaspago-paged) |  |
| `GET` | [`FormasPago`](#ep-get-formaspago) |  |
| `GET` | [`FormasPago/{id}`](#ep-get-formaspago-id) |  |
| `GET` | [`FormasPago?codigo={codigo}`](#ep-get-formaspago-2) |  |

<a id="ep-get-formaspago-paged"></a>
##### `GET /FormasPago/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formaspago"></a>
##### `GET /FormasPago`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formaspago-id"></a>
##### `GET /FormasPago/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-formaspago-2"></a>
##### `GET /FormasPago?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-jornadas"></a>
#### Jornadas

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Jornadas/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-jornadas-paged) |  |
| `GET` | [`Jornadas`](#ep-get-jornadas) |  |
| `GET` | [`Jornadas/{id}`](#ep-get-jornadas-id) |  |
| `GET` | [`Jornadas?codigo={codigo}`](#ep-get-jornadas-2) |  |

<a id="ep-get-jornadas-paged"></a>
##### `GET /Jornadas/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-jornadas"></a>
##### `GET /Jornadas`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-jornadas-id"></a>
##### `GET /Jornadas/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-jornadas-2"></a>
##### `GET /Jornadas?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-localidades"></a>
#### Localidades

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Localidades/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-localidades-paged) |  |
| `GET` | [`Localidades/Estado?codigo={codigo}`](#ep-get-localidades-estado) |  |
| `GET` | [`Localidades`](#ep-get-localidades) |  |
| `GET` | [`Localidades/{id}`](#ep-get-localidades-id) |  |
| `GET` | [`Localidades?codigo={codigo}`](#ep-get-localidades-2) |  |

<a id="ep-get-localidades-paged"></a>
##### `GET /Localidades/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CodigoPais` | query | string | No |  |
| `CodigoEstado` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-localidades-estado"></a>
##### `GET /Localidades/Estado?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-localidades"></a>
##### `GET /Localidades`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-localidades-id"></a>
##### `GET /Localidades/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-localidades-2"></a>
##### `GET /Localidades?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-municipios"></a>
#### Municipios

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Municipios/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-municipios-paged) |  |
| `GET` | [`Municipios/Estado?codigo={codigo}`](#ep-get-municipios-estado) |  |
| `GET` | [`Municipios`](#ep-get-municipios) |  |
| `GET` | [`Municipios/{id}`](#ep-get-municipios-id) |  |
| `GET` | [`Municipios?codigo={codigo}`](#ep-get-municipios-2) |  |

<a id="ep-get-municipios-paged"></a>
##### `GET /Municipios/Paged?CodigoPais={CodigoPais}&CodigoEstado={CodigoEstado}&Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `CodigoPais` | query | string | No |  |
| `CodigoEstado` | query | string | No |  |
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-municipios-estado"></a>
##### `GET /Municipios/Estado?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-municipios"></a>
##### `GET /Municipios`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-municipios-id"></a>
##### `GET /Municipios/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-municipios-2"></a>
##### `GET /Municipios?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-nivelesestudio"></a>
#### NivelesEstudio

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`NivelesEstudio`](#ep-get-nivelesestudio) |  |
| `GET` | [`NivelesEstudio/{id}`](#ep-get-nivelesestudio-id) |  |
| `GET` | [`NivelesEstudio?nombre={nombre}`](#ep-get-nivelesestudio-2) |  |

<a id="ep-get-nivelesestudio"></a>
##### `GET /NivelesEstudio`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nivelesestudio-id"></a>
##### `GET /NivelesEstudio/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-nivelesestudio-2"></a>
##### `GET /NivelesEstudio?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-otrospagos"></a>
#### OtrosPagos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`OtrosPagos/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-otrospagos-paged) |  |
| `GET` | [`OtrosPagos`](#ep-get-otrospagos) |  |
| `GET` | [`OtrosPagos/{id}`](#ep-get-otrospagos-id) |  |
| `GET` | [`OtrosPagos?codigo={codigo}`](#ep-get-otrospagos-2) |  |

<a id="ep-get-otrospagos-paged"></a>
##### `GET /OtrosPagos/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-otrospagos"></a>
##### `GET /OtrosPagos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-otrospagos-id"></a>
##### `GET /OtrosPagos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-otrospagos-2"></a>
##### `GET /OtrosPagos?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-paises"></a>
#### Paises

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Paises/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-paises-paged) |  |
| `GET` | [`Paises`](#ep-get-paises) |  |
| `GET` | [`Paises/{id}`](#ep-get-paises-id) |  |
| `GET` | [`Paises?codigo={codigo}`](#ep-get-paises-2) |  |

<a id="ep-get-paises-paged"></a>
##### `GET /Paises/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-paises"></a>
##### `GET /Paises`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-paises-id"></a>
##### `GET /Paises/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-paises-2"></a>
##### `GET /Paises?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-percepciones"></a>
#### Percepciones

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Percepciones/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-percepciones-paged) |  |
| `GET` | [`Percepciones`](#ep-get-percepciones) |  |
| `GET` | [`Percepciones/{id}`](#ep-get-percepciones-id) |  |
| `GET` | [`Percepciones?codigo={codigo}`](#ep-get-percepciones-2) |  |

<a id="ep-get-percepciones-paged"></a>
##### `GET /Percepciones/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepciones"></a>
##### `GET /Percepciones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepciones-id"></a>
##### `GET /Percepciones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-percepciones-2"></a>
##### `GET /Percepciones?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-periodicidad"></a>
#### Periodicidad

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Periodicidad`](#ep-get-periodicidad) |  |

<a id="ep-get-periodicidad"></a>
##### `GET /Periodicidad`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-profesiones"></a>
#### Profesiones

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Profesiones/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-profesiones-paged) |  |
| `GET` | [`Profesiones`](#ep-get-profesiones) |  |
| `GET` | [`Profesiones/{id}`](#ep-get-profesiones-id) |  |
| `GET` | [`Profesiones?nombre={nombre}`](#ep-get-profesiones-2) |  |

<a id="ep-get-profesiones-paged"></a>
##### `GET /Profesiones/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-profesiones"></a>
##### `GET /Profesiones`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-profesiones-id"></a>
##### `GET /Profesiones/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-profesiones-2"></a>
##### `GET /Profesiones?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-ramaincapacidad"></a>
#### RamaIncapacidad

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`RamaIncapacidad/Clave?codigo={codigo}`](#ep-get-ramaincapacidad-clave) |  |
| `GET` | [`RamaIncapacidad/Nombre?nombre={nombre}`](#ep-get-ramaincapacidad-nombre) |  |
| `GET` | [`RamaIncapacidad`](#ep-get-ramaincapacidad) |  |
| `GET` | [`RamaIncapacidad/{id}`](#ep-get-ramaincapacidad-id) |  |

<a id="ep-get-ramaincapacidad-clave"></a>
##### `GET /RamaIncapacidad/Clave?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-ramaincapacidad-nombre"></a>
##### `GET /RamaIncapacidad/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-ramaincapacidad"></a>
##### `GET /RamaIncapacidad`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-ramaincapacidad-id"></a>
##### `GET /RamaIncapacidad/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-regimen"></a>
#### Regimen

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Regimen/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-regimen-paged) |  |
| `GET` | [`Regimen`](#ep-get-regimen) |  |
| `GET` | [`Regimen/{id}`](#ep-get-regimen-id) |  |
| `GET` | [`Regimen?codigo={codigo}`](#ep-get-regimen-2) |  |

<a id="ep-get-regimen-paged"></a>
##### `GET /Regimen/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen"></a>
##### `GET /Regimen`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-id"></a>
##### `GET /Regimen/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-2"></a>
##### `GET /Regimen?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-regimenfiscal"></a>
#### RegimenFiscal

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Regimen/Fiscal`](#ep-get-regimen-fiscal) |  |
| `GET` | [`Regimen/Fiscal/Paged?Start={Start}&Limit={Limit}&Search={Search}`](#ep-get-regimen-fiscal-paged) |  |
| `GET` | [`Regimen/Fiscal/{id}`](#ep-get-regimen-fiscal-id) |  |
| `GET` | [`Regimen/Fiscal?codigo={codigo}`](#ep-get-regimen-fiscal-2) |  |
| `GET` | [`Regimen/Fiscal/Persona/{id}`](#ep-get-regimen-fiscal-persona-id) |  |

<a id="ep-get-regimen-fiscal"></a>
##### `GET /Regimen/Fiscal`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-fiscal-paged"></a>
##### `GET /Regimen/Fiscal/Paged?Start={Start}&Limit={Limit}&Search={Search}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `Start` | query | integer | No |  |
| `Limit` | query | integer | No |  |
| `Search` | query | string | No |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-fiscal-id"></a>
##### `GET /Regimen/Fiscal/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-fiscal-2"></a>
##### `GET /Regimen/Fiscal?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-regimen-fiscal-persona-id"></a>
##### `GET /Regimen/Fiscal/Persona/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | [TipoPersonaEnum](#modelo-tipopersonaenum) | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-sangre"></a>
#### Sangre

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Sangre/Codigo?codigo={codigo}`](#ep-get-sangre-codigo) |  |
| `GET` | [`Sangre/Nombre?nombre={nombre}`](#ep-get-sangre-nombre) |  |
| `GET` | [`Sangre`](#ep-get-sangre) |  |
| `GET` | [`Sangre/{id}`](#ep-get-sangre-id) |  |

<a id="ep-get-sangre-codigo"></a>
##### `GET /Sangre/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sangre-nombre"></a>
##### `GET /Sangre/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sangre"></a>
##### `GET /Sangre`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sangre-id"></a>
##### `GET /Sangre/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-secuelaconsecuencia"></a>
#### SecuelaConsecuencia

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`SecuelaConsecuencia/Clave?codigo={codigo}`](#ep-get-secuelaconsecuencia-clave) |  |
| `GET` | [`SecuelaConsecuencia/Nombre?nombre={nombre}`](#ep-get-secuelaconsecuencia-nombre) |  |
| `GET` | [`SecuelaConsecuencia`](#ep-get-secuelaconsecuencia) |  |
| `GET` | [`SecuelaConsecuencia/{id}`](#ep-get-secuelaconsecuencia-id) |  |

<a id="ep-get-secuelaconsecuencia-clave"></a>
##### `GET /SecuelaConsecuencia/Clave?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-secuelaconsecuencia-nombre"></a>
##### `GET /SecuelaConsecuencia/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-secuelaconsecuencia"></a>
##### `GET /SecuelaConsecuencia`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-secuelaconsecuencia-id"></a>
##### `GET /SecuelaConsecuencia/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-sexos"></a>
#### Sexos

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`Sexos`](#ep-get-sexos) |  |
| `GET` | [`Sexos/{id}`](#ep-get-sexos-id) |  |
| `GET` | [`Sexos?nombre={nombre}`](#ep-get-sexos-2) |  |

<a id="ep-get-sexos"></a>
##### `GET /Sexos`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sexos-id"></a>
##### `GET /Sexos/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-sexos-2"></a>
##### `GET /Sexos?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipocausabaja"></a>
#### TipoCausaBaja

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoCausaBaja/Codigo?codigo={codigo}`](#ep-get-tipocausabaja-codigo) |  |
| `GET` | [`TipoCausaBaja/Nombre?nombre={nombre}`](#ep-get-tipocausabaja-nombre) |  |
| `GET` | [`TipoCausaBaja`](#ep-get-tipocausabaja) |  |
| `GET` | [`TipoCausaBaja/{id}`](#ep-get-tipocausabaja-id) |  |

<a id="ep-get-tipocausabaja-codigo"></a>
##### `GET /TipoCausaBaja/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipocausabaja-nombre"></a>
##### `GET /TipoCausaBaja/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipocausabaja"></a>
##### `GET /TipoCausaBaja`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipocausabaja-id"></a>
##### `GET /TipoCausaBaja/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipodocumentacion"></a>
#### TipoDocumentacion

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoDocumentacion`](#ep-get-tipodocumentacion) |  |
| `GET` | [`TipoDocumentacion/{id}`](#ep-get-tipodocumentacion-id) |  |

<a id="ep-get-tipodocumentacion"></a>
##### `GET /TipoDocumentacion`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipodocumentacion-id"></a>
##### `GET /TipoDocumentacion/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipojornada"></a>
#### TipoJornada

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoJornada/Codigo?codigo={codigo}`](#ep-get-tipojornada-codigo) |  |
| `GET` | [`TipoJornada/Nombre?nombre={nombre}`](#ep-get-tipojornada-nombre) |  |
| `GET` | [`TipoJornada`](#ep-get-tipojornada) |  |
| `GET` | [`TipoJornada/{id}`](#ep-get-tipojornada-id) |  |

<a id="ep-get-tipojornada-codigo"></a>
##### `GET /TipoJornada/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipojornada-nombre"></a>
##### `GET /TipoJornada/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipojornada"></a>
##### `GET /TipoJornada`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipojornada-id"></a>
##### `GET /TipoJornada/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipomovimiento"></a>
#### TipoMovimiento

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoMovimiento/Codigo?codigo={codigo}`](#ep-get-tipomovimiento-codigo) |  |
| `GET` | [`TipoMovimiento/Nombre?nombre={nombre}`](#ep-get-tipomovimiento-nombre) |  |
| `GET` | [`TipoMovimiento`](#ep-get-tipomovimiento) |  |
| `GET` | [`TipoMovimiento/{id}`](#ep-get-tipomovimiento-id) |  |

<a id="ep-get-tipomovimiento-codigo"></a>
##### `GET /TipoMovimiento/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipomovimiento-nombre"></a>
##### `GET /TipoMovimiento/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipomovimiento"></a>
##### `GET /TipoMovimiento`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipomovimiento-id"></a>
##### `GET /TipoMovimiento/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipopension"></a>
#### TipoPension

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoPension/Codigo?codigo={codigo}`](#ep-get-tipopension-codigo) |  |
| `GET` | [`TipoPension/Nombre?nombre={nombre}`](#ep-get-tipopension-nombre) |  |
| `GET` | [`TipoPension`](#ep-get-tipopension) |  |
| `GET` | [`TipoPension/{id}`](#ep-get-tipopension-id) |  |

<a id="ep-get-tipopension-codigo"></a>
##### `GET /TipoPension/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipopension-nombre"></a>
##### `GET /TipoPension/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipopension"></a>
##### `GET /TipoPension`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipopension-id"></a>
##### `GET /TipoPension/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tiporiesgo"></a>
#### TipoRiesgo

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoRiesgo/Clave?codigo={codigo}`](#ep-get-tiporiesgo-clave) |  |
| `GET` | [`TipoRiesgo/Nombre?nombre={nombre}`](#ep-get-tiporiesgo-nombre) |  |
| `GET` | [`TipoRiesgo`](#ep-get-tiporiesgo) |  |
| `GET` | [`TipoRiesgo/{id}`](#ep-get-tiporiesgo-id) |  |

<a id="ep-get-tiporiesgo-clave"></a>
##### `GET /TipoRiesgo/Clave?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tiporiesgo-nombre"></a>
##### `GET /TipoRiesgo/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tiporiesgo"></a>
##### `GET /TipoRiesgo`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tiporiesgo-id"></a>
##### `GET /TipoRiesgo/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ctrl-tipotrabajador"></a>
#### TipoTrabajador

| Método | Ruta | Body |
|---|---|---|
| `GET` | [`TipoTrabajador/Codigo?codigo={codigo}`](#ep-get-tipotrabajador-codigo) |  |
| `GET` | [`TipoTrabajador/Nombre?nombre={nombre}`](#ep-get-tipotrabajador-nombre) |  |
| `GET` | [`TipoTrabajador`](#ep-get-tipotrabajador) |  |
| `GET` | [`TipoTrabajador/{id}`](#ep-get-tipotrabajador-id) |  |

<a id="ep-get-tipotrabajador-codigo"></a>
##### `GET /TipoTrabajador/Codigo?codigo={codigo}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `codigo` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipotrabajador-nombre"></a>
##### `GET /TipoTrabajador/Nombre?nombre={nombre}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `nombre` | query | string | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipotrabajador"></a>
##### `GET /TipoTrabajador`

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="ep-get-tipotrabajador-id"></a>
##### `GET /TipoTrabajador/{id}`

| Parámetro | En | Tipo | Requerido | Notas |
|---|---|---|---|---|
| `id` | ruta | integer | Sí |  |

**Respuesta:** `IHttpActionResult` (sin esquema publicado)

<a id="modelos"></a>
## 4. Modelos (DTO y enums)

Todos los modelos que aparecen en los bodies, incluidos los anidados. Los tipos enlazados llevan a su propio modelo.

**DTO:** [AsistenciaComentarioDto](#modelo-asistenciacomentariodto), [AsistenciaEmpleadoEscrituraDto](#modelo-asistenciaempleadoescrituradto), [AsistenciaEmpleadoFechaNominaAutorizadaDto](#modelo-asistenciaempleadofechanominaautorizadadto), [AsistenciaEnviarIncidenciaDto](#modelo-asistenciaenviarincidenciadto), [AsistenciaEscrituraDto](#modelo-asistenciaescrituradto), [AsistenciaNominaNoFiscalEscrituraDto](#modelo-asistencianominanofiscalescrituradto), [AyudaConciliacionEscrituraDto](#modelo-ayudaconciliacionescrituradto), [BancoDto](#modelo-bancodto), [BaseCotizacionDto](#modelo-basecotizaciondto), [BiotimeEmployeeDto](#modelo-biotimeemployeedto), [BuzonAddControlDto](#modelo-buzonaddcontroldto), [BuzonAddControlEscrituraDto](#modelo-buzonaddcontrolescrituradto), [BuzonCfdiEscrituraDto](#modelo-buzoncfdiescrituradto), [BuzonCfdiNodosXmlDto](#modelo-buzoncfdinodosxmldto), [ClasificacionDto](#modelo-clasificaciondto), [CodigoPostalDto](#modelo-codigopostaldto), [ColoniaDto](#modelo-coloniadto), [ConciliadorDto](#modelo-conciliadordto), [ConfiguracionConexionEscrituraDto](#modelo-configuracionconexionescrituradto), [ContratoDesgloseDto](#modelo-contratodesglosedto), [ContratoDesgloseEscrituraDto](#modelo-contratodesgloseescrituradto), [ContratoDto](#modelo-contratodto), [ContratoEscrituraDto](#modelo-contratoescrituradto), [ContratoRetencionExternaDto](#modelo-contratoretencionexternadto), [ContratoRetencionExternaEscrituraDto](#modelo-contratoretencionexternaescrituradto), [ContratoTipoDto](#modelo-contratotipodto), [CorporativoDto](#modelo-corporativodto), [CredencialesDto](#modelo-credencialesdto), [DepartamentoDto](#modelo-departamentodto), [DepartamentoEscrituraDto](#modelo-departamentoescrituradto), [DireccionDto](#modelo-direcciondto), [EmpleadoDatosMedicosDto](#modelo-empleadodatosmedicosdto), [EmpleadoDatosMedicosEscrituraDto](#modelo-empleadodatosmedicosescrituradto), [EmpleadoDireccionDto](#modelo-empleadodirecciondto), [EmpleadoDireccionEscrituraDto](#modelo-empleadodireccionescrituradto), [EmpleadoDocumentacionesEscrituraDto](#modelo-empleadodocumentacionesescrituradto), [EmpleadoDto](#modelo-empleadodto), [EmpleadoEscrituraDto](#modelo-empleadoescrituradto), [EmpleadoEstudiosEscrituraDto](#modelo-empleadoestudiosescrituradto), [EmpleadoMovimientoEscrituraDto](#modelo-empleadomovimientoescrituradto), [EmpleadoSubcontratacionEscrituraDto](#modelo-empleadosubcontratacionescrituradto), [EmpresaCorreoEscrituraDto](#modelo-empresacorreoescrituradto), [EmpresaDto](#modelo-empresadto), [EmpresaEscrituraDto](#modelo-empresaescrituradto), [EmpresaFielEscrituraDto](#modelo-empresafielescrituradto), [EmpresaTimbradoEscrituraDto](#modelo-empresatimbradoescrituradto), [EsquemaPagoDto](#modelo-esquemapagodto), [EsquemaPagoEscrituraDto](#modelo-esquemapagoescrituradto), [EstadoCivilDto](#modelo-estadocivildto), [EstadoDto](#modelo-estadodto), [Estatus](#modelo-estatus), [EstudiosDto](#modelo-estudiosdto), [FormaPagoDto](#modelo-formapagodto), [FormatoDatosFiscalesPdfDto](#modelo-formatodatosfiscalespdfdto), [HttpContent](#modelo-httpcontent), [HttpMethod](#modelo-httpmethod), [HttpRequestMessage](#modelo-httprequestmessage), [HttpResponseMessage](#modelo-httpresponsemessage), [IHttpActionResult](#modelo-ihttpactionresult), [IclockTransactionDto](#modelo-iclocktransactiondto), [IncidenciaFiniquitoEscrituraDto](#modelo-incidenciafiniquitoescrituradto), [JornadaDto](#modelo-jornadadto), [LocalidadDto](#modelo-localidaddto), [LogEscrituraDto](#modelo-logescrituradto), [MunicipioDto](#modelo-municipiodto), [NivelEstudioDto](#modelo-nivelestudiodto), [NominaCalculosDto](#modelo-nominacalculosdto), [NominaCatalogoDto](#modelo-nominacatalogodto), [NominaCatalogoEscrituraDto](#modelo-nominacatalogoescrituradto), [NominaDto](#modelo-nominadto), [NominaEscrituraDto](#modelo-nominaescrituradto), [NominaExtraordinariaDto](#modelo-nominaextraordinariadto), [NominaExtraordinariaEscrituraDto](#modelo-nominaextraordinariaescrituradto), [NominaIncidenciaCalculosDto](#modelo-nominaincidenciacalculosdto), [NominaIncidenciaDto](#modelo-nominaincidenciadto), [NominaIncidenciaEscrituraDto](#modelo-nominaincidenciaescrituradto), [NominaIncidenciaExtraordinariaDto](#modelo-nominaincidenciaextraordinariadto), [NominaIncidenciaExtraordinariaEscrituraDto](#modelo-nominaincidenciaextraordinariaescrituradto), [NominaIncidenciaPdEscrituraDto](#modelo-nominaincidenciapdescrituradto), [NominaIncidenciaProyEscrituraDto](#modelo-nominaincidenciaproyescrituradto), [NominaIncidenciaPtuDto](#modelo-nominaincidenciaptudto), [NominaIncidenciaPtuEscrituraDto](#modelo-nominaincidenciaptuescrituradto), [NominaIncidenciasMultiplesCentrosCostosEscrituraDto](#modelo-nominaincidenciasmultiplescentroscostosescrituradto), [NominaParametrosDto](#modelo-nominaparametrosdto), [NominaParametrosEscrituraDto](#modelo-nominaparametrosescrituradto), [NominaPtuDto](#modelo-nominaptudto), [NominaPtuEscrituraDto](#modelo-nominaptuescrituradto), [NominaReciboDto](#modelo-nominarecibodto), [NominaReciboEscrituraDto](#modelo-nominareciboescrituradto), [NominaSdiDto](#modelo-nominasdidto), [NominaSdiEscrituraDto](#modelo-nominasdiescrituradto), [PaisDto](#modelo-paisdto), [PercepcionDeduccionEscrituraDto](#modelo-percepciondeduccionescrituradto), [PeriodicidadDto](#modelo-periodicidaddto), [Persona](#modelo-persona), [PeticionPaqueteSatEscrituraDto](#modelo-peticionpaquetesatescrituradto), [PeticionPaqueteSatEscrituraFielDto](#modelo-peticionpaquetesatescriturafieldto), [ProfesionDto](#modelo-profesiondto), [ProveedorEscrituraDto](#modelo-proveedorescrituradto), [PuestoDto](#modelo-puestodto), [PuestoEscrituraDto](#modelo-puestoescrituradto), [RegimenEmpleadoDto](#modelo-regimenempleadodto), [RegimenFiscalDto](#modelo-regimenfiscaldto), [RegistroPatronalDto](#modelo-registropatronaldto), [RegistroPatronalEscrituraDto](#modelo-registropatronalescrituradto), [RelacionSatAddControlEscrituraDto](#modelo-relacionsataddcontrolescrituradto), [RetencionExternaEmpleadoEscrituraDto](#modelo-retencionexternaempleadoescrituradto), [RolEscrituraDto](#modelo-rolescrituradto), [RolPermisoEscrituraDto](#modelo-rolpermisoescrituradto), [SexoDto](#modelo-sexodto), [SucursalDto](#modelo-sucursaldto), [SucursalEscrituraDto](#modelo-sucursalescrituradto), [SueldoDesgloseDto](#modelo-sueldodesglosedto), [TarifaCoutaObreroPatronalDto](#modelo-tarifacoutaobreropatronaldto), [TarifaFactorDeIntegracionDto](#modelo-tarifafactordeintegraciondto), [TarifaFactorDeIntegracionEscrituraDto](#modelo-tarifafactordeintegracionescrituradto), [TarifaFactorProporcionSeptimoDiaDto](#modelo-tarifafactorproporcionseptimodiadto), [TarifaIsrDto](#modelo-tarifaisrdto), [TarifaIsrEscrituraDto](#modelo-tarifaisrescrituradto), [TarifaSalarioMinimoDto](#modelo-tarifasalariominimodto), [TarifaSalarioMinimoEscrituraDto](#modelo-tarifasalariominimoescrituradto), [TarifaSubsidioDto](#modelo-tarifasubsidiodto), [TarifaSubsidioEscrituraDto](#modelo-tarifasubsidioescrituradto), [TarifaUmaDto](#modelo-tarifaumadto), [TarifaUmaEscrituraDto](#modelo-tarifaumaescrituradto), [TarifaUmiDto](#modelo-tarifaumidto), [TarifaUmiEscrituraDto](#modelo-tarifaumiescrituradto), [TipoAplicacionBonoDto](#modelo-tipoaplicacionbonodto), [TipoEmpleadoDto](#modelo-tipoempleadodto), [TipoJornadaDto](#modelo-tipojornadadto), [TipoPensionDto](#modelo-tipopensiondto), [TipoSangreDto](#modelo-tiposangredto), [TipoTrabajadorDto](#modelo-tipotrabajadordto), [TurnoDto](#modelo-turnodto), [UsuarioEscrituraDto](#modelo-usuarioescrituradto), [UsuarioRolEscrituraDto](#modelo-usuariorolescrituradto), [UsuarioSucursalEscrituraDto](#modelo-usuariosucursalescrituradto), [VacacionEscrituraDto](#modelo-vacacionescrituradto), [Version](#modelo-version)

**Enums:** [AccionesEnum](#modelo-accionesenum), [EstatusEnum](#modelo-estatusenum), [HttpStatusCode](#modelo-httpstatuscode), [NominaTipoMovimientoEnum](#modelo-nominatipomovimientoenum), [TipoPercepcionEnum](#modelo-tipopercepcionenum), [TipoPersonaEnum](#modelo-tipopersonaenum)

<a id="modelo-accionesenum"></a>
### AccionesEnum

| Nombre | Valor |
|---|---|
| `Registro` | `1` |
| `CargaMasiva` | `2` |
| `Reintegrar` | `3` |
| `Asignar` | `4` |
| `Configurar` | `5` |
| `Actualizar` | `6` |
| `Modificacion` | `7` |
| `Eliminacion` | `8` |
| `Baja` | `9` |
| `Finiquitar` | `10` |
| `Consultar` | `11` |
| `Descargar` | `12` |
| `Imprimir` | `13` |

<a id="modelo-asistenciacomentariodto"></a>
### AsistenciaComentarioDto

Body de: [`POST AsistenciaEmpleado/PostComentario`](#ep-post-asistenciaempleado-postcomentario)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `IdAsistencia` | integer |  |
| `Comentario` | string |  |
| `IdUsuarioRegistro` | integer |  |
| `FechaRegistro` | date |  |
| `IdUsuarioModifico` | integer |  |
| `FechaModificacion` | date |  |
| `Activo` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "idAsistencia": 2,
  "comentario": "sample string 3",
  "idUsuarioRegistro": 4,
  "fechaRegistro": "2026-12-15T16:00:57.9259926-08:00",
  "idUsuarioModifico": 6,
  "fechaModificacion": "2026-12-15T16:00:57.9259926-08:00",
  "activo": true
}
```
</details>

<a id="modelo-asistenciaempleadoescrituradto"></a>
### AsistenciaEmpleadoEscrituraDto

Body de: [`POST AsistenciaEmpleado/PostSalida`](#ep-post-asistenciaempleado-postsalida), [`POST AsistenciaEmpleado/PostFoto`](#ep-post-asistenciaempleado-postfoto), [`POST AsistenciaEmpleado`](#ep-post-asistenciaempleado), [`PUT AsistenciaEmpleado/EditarHora`](#ep-put-asistenciaempleado-editarhora)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer |  |
| `SucursalId` | integer |  |
| `ValorDia` | string |  |
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `EstatusAutorizacion` | boolean |  |
| `EstatusAplicarNomina` | boolean |  |
| `RutaFotoDia` | string |  |
| `EstatusDiaBloqueado` | boolean |  |
| `Foto` | string |  |
| `EmpresaId` | integer |  |
| `FechaAsistencia` | date |  |
| `FechaSalida` | date |  |
| `Comentario` | string |  |
| `Fechas` | Collection of date |  |
| `Hora` | string |  |
| `Biometrico` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "sucursalId": 1,
  "valorDia": "sample string 2",
  "fechaInicio": "2026-12-15T15:58:19.8798724-08:00",
  "fechaFin": "2026-12-15T15:58:19.8798724-08:00",
  "estatusAutorizacion": true,
  "estatusAplicarNomina": true,
  "rutaFotoDia": "sample string 7",
  "estatusDiaBloqueado": true,
  "foto": "sample string 9",
  "empresaId": 10,
  "fechaAsistencia": "2026-12-15T15:58:19.8798724-08:00",
  "fechaSalida": "2026-12-15T15:58:19.8798724-08:00",
  "comentario": "sample string 13",
  "fechas": [
    "2026-12-15T15:58:19.8798724-08:00",
    "2026-12-15T15:58:19.8798724-08:00"
  ],
  "hora": "sample string 14",
  "biometrico": true
}
```
</details>

<a id="modelo-asistenciaempleadofechanominaautorizadadto"></a>
### AsistenciaEmpleadoFechaNominaAutorizadaDto

Body de: [`POST AsistenciaEmpleado/PostFechaNominaAutorizada`](#ep-post-asistenciaempleado-postfechanominaautorizada)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaId` | integer |  |
| `FechaAutorizada` | date |  |
| `IdUsuarioRegistro` | integer |  |
| `FechaRegistro` | date |  |
| `IdUsuarioModifico` | integer |  |
| `FechaModificacion` | date |  |
| `Activo` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaId": 2,
  "fechaAutorizada": "2026-12-15T16:00:57.8947415-08:00",
  "idUsuarioRegistro": 4,
  "fechaRegistro": "2026-12-15T16:00:57.8947415-08:00",
  "idUsuarioModifico": 6,
  "fechaModificacion": "2026-12-15T16:00:57.8947415-08:00",
  "activo": true
}
```
</details>

<a id="modelo-asistenciaenviarincidenciadto"></a>
### AsistenciaEnviarIncidenciaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `NominaId` | integer |  |
| `ContratoId` | integer |  |
| `AsistenciaId` | integer |  |
| `IncidenciaId` | integer |  |
| `EmpleadoId` | integer |  |
| `SucursalId` | integer |  |

<a id="modelo-asistenciaescrituradto"></a>
### AsistenciaEscrituraDto

Body de: [`POST Asistencia/PostFoto`](#ep-post-asistencia-postfoto), [`POST Asistencia`](#ep-post-asistencia)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer |  |
| `SucursalId` | integer |  |
| `ValorDia1` | string |  |
| `ValorDia2` | string |  |
| `ValorDia3` | string |  |
| `ValorDia4` | string |  |
| `ValorDia5` | string |  |
| `ValorDia6` | string |  |
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `EstatusAutorizacion` | boolean |  |
| `EstatusAplicarNomina` | boolean |  |
| `RutaFotoDia1` | string |  |
| `RutaFotoDia2` | string |  |
| `RutaFotoDia3` | string |  |
| `RutaFotoDia4` | string |  |
| `RutaFotoDia5` | string |  |
| `RutaFotoDia6` | string |  |
| `DiaSeleccionado` | integer |  |
| `Foto` | string |  |
| `EmpresaId` | integer |  |
| `Fechas` | Collection of date |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "sucursalId": 2,
  "valorDia1": "sample string 3",
  "valorDia2": "sample string 4",
  "valorDia3": "sample string 5",
  "valorDia4": "sample string 6",
  "valorDia5": "sample string 7",
  "valorDia6": "sample string 8",
  "fechaInicio": "2026-12-15T16:00:57.722867-08:00",
  "fechaFin": "2026-12-15T16:00:57.722867-08:00",
  "estatusAutorizacion": true,
  "estatusAplicarNomina": true,
  "rutaFotoDia1": "sample string 13",
  "rutaFotoDia2": "sample string 14",
  "rutaFotoDia3": "sample string 15",
  "rutaFotoDia4": "sample string 16",
  "rutaFotoDia5": "sample string 17",
  "rutaFotoDia6": "sample string 18",
  "diaSeleccionado": 19,
  "foto": "sample string 20",
  "empresaId": 21,
  "fechas": [
    "2026-12-15T16:00:57.722867-08:00",
    "2026-12-15T16:00:57.722867-08:00"
  ]
}
```
</details>

<a id="modelo-asistencianominanofiscalescrituradto"></a>
### AsistenciaNominaNoFiscalEscrituraDto

Body de: [`POST AsistenciaNominasNF/PostReporteNominaNF`](#ep-post-asistencianominasnf-postreportenominanf)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `IdNomina` | integer |  |
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `RutaArchivo` | string |  |
| `Archivo` | string |  |
| `IdUsuario` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "idNomina": 1,
  "fechaInicio": "2026-12-15T16:00:57.9884918-08:00",
  "fechaFin": "2026-12-15T16:00:57.9884918-08:00",
  "rutaArchivo": "sample string 4",
  "archivo": "sample string 5",
  "idUsuario": 6
}
```
</details>

<a id="modelo-ayudaconciliacionescrituradto"></a>
### AyudaConciliacionEscrituraDto

Body de: [`PUT AyudaConciliacion`](#ep-put-ayudaconciliacion)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `ArchivoPDF` | Collection of byte |  |
| `RutaVideo` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "archivoPDF": "QEA=",
  "rutaVideo": "sample string 1"
}
```
</details>

<a id="modelo-bancodto"></a>
### BancoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `NombreOrazonSocial` | string |  |

<a id="modelo-basecotizaciondto"></a>
### BaseCotizacionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-biotimeemployeedto"></a>
### BiotimeEmployeeDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `emp_code` | string |  |
| `first_name` | string |  |
| `last_name` | string |  |
| `nickname` | string |  |
| `device_password` | string |  |
| `card_no` | string |  |
| `department` | integer |  |
| `position` | string |  |
| `hire_date` | string |  |
| `gender` | string |  |
| `birthday` | string |  |
| `verify_mode` | integer |  |
| `emp_type` | integer |  |
| `contact_tel` | string |  |
| `office_tel` | string |  |
| `mobile` | string |  |
| `national` | string |  |
| `city` | string |  |
| `address` | string |  |
| `postcode` | string |  |
| `email` | string |  |
| `enroll_sn` | string |  |
| `ssn` | string |  |
| `religion` | string |  |
| `enable_att` | boolean |  |
| `enable_overtime` | boolean |  |
| `enable_holiday` | boolean |  |
| `dev_privilege` | integer |  |
| `self_password` | string |  |
| `flow_role` | Collection of Object |  |
| `area` | Collection of integer |  |
| `app_status` | integer |  |
| `app_role` | integer |  |
| `update_time` | string |  |
| `fingerprint` | string |  |
| `face` | string |  |
| `palm` | string |  |
| `vl_face` | string |  |

<a id="modelo-buzonaddcontroldto"></a>
### BuzonAddControlDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `IdBuzonXML` | integer |  |
| `Tipo` | string |  |
| `Serie` | string |  |
| `Folio` | string |  |
| `Total` | decimal number |  |
| `Subtotal` | decimal number |  |
| `IVA` | decimal number |  |
| `Descuentos` | decimal number |  |
| `Fecha` | date |  |
| `EmisorRFC` | string |  |
| `EmisorRazonSocial` | string |  |
| `Concepto` | string |  |
| `ReceptorRFC` | string |  |
| `ReceptorRazonSocial` | string |  |
| `UUID` | string |  |
| `ArchivoXML` | string |  |
| `TipoComprobante` | string |  |
| `Cancelado` | boolean |  |
| `SubTipoDeComprobante` | string |  |
| `FormaPago` | string |  |
| `MetodoPago` | string |  |
| `Complemento` | [BuzonCfdiNodosXmlDto](#modelo-buzoncfdinodosxmldto) |  |
| `IsFromSat` | boolean |  |
| `IdSat` | integer |  |

<a id="modelo-buzonaddcontrolescrituradto"></a>
### BuzonAddControlEscrituraDto

Body de: [`POST BuzonAddControl/Guardar/{rfc}`](#ep-post-buzonaddcontrol-guardar-rfc)

| Propiedad | Tipo | Notas |
|---|---|---|
| `IdBuzonXML` | integer |  |
| `Tipo` | string |  |
| `Serie` | string |  |
| `Folio` | string |  |
| `Total` | decimal number |  |
| `Subtotal` | decimal number |  |
| `IVA` | decimal number |  |
| `Descuentos` | decimal number |  |
| `Fecha` | date |  |
| `EmisorRFC` | string |  |
| `EmisorRazonSocial` | string |  |
| `Concepto` | string |  |
| `ReceptorRFC` | string |  |
| `ReceptorRazonSocial` | string |  |
| `UUID` | string |  |
| `ArchivoXML` | string |  |
| `TipoComprobante` | string |  |
| `Cancelado` | boolean |  |
| `SubTipoDeComprobante` | string |  |
| `FormaPago` | string |  |
| `MetodoPago` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "idBuzonXML": 1,
  "tipo": "sample string 1",
  "serie": "sample string 2",
  "folio": "sample string 3",
  "total": 4.0,
  "subtotal": 5.0,
  "iva": 6.0,
  "descuentos": 7.0,
  "fecha": "2026-12-15T16:00:58.0978682-08:00",
  "emisorRFC": "sample string 9",
  "emisorRazonSocial": "sample string 10",
  "concepto": "sample string 11",
  "receptorRFC": "sample string 12",
  "receptorRazonSocial": "sample string 13",
  "uuid": "sample string 14",
  "archivoXML": "sample string 15",
  "tipoComprobante": "sample string 16",
  "cancelado": true,
  "subTipoDeComprobante": "sample string 18",
  "formaPago": "sample string 19",
  "metodoPago": "sample string 20"
}
```
</details>

<a id="modelo-buzoncfdiescrituradto"></a>
### BuzonCfdiEscrituraDto

Body de: [`POST BuzonCfdi`](#ep-post-buzoncfdi)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Tipo` | string |  |
| `Serie` | string |  |
| `Folio` | string |  |
| `UUID` | string |  |
| `Total` | decimal number |  |
| `Subtotal` | decimal number |  |
| `IVA` | decimal number |  |
| `FechaRegistro` | string |  |
| `TipoComprobante` | string |  |
| `EmisorRFC` | string |  |
| `EmisorRazonSocial` | string |  |
| `ReceptorRFC` | string |  |
| `ReceptorRazonSocial` | string |  |
| `Concepto` | string |  |
| `RutaDocumento` | string |  |
| `SolicitanteRFC` | string |  |
| `Complemento` | [BuzonCfdiNodosXmlDto](#modelo-buzoncfdinodosxmldto) |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "tipo": "sample string 1",
  "serie": "sample string 2",
  "folio": "sample string 3",
  "uuid": "sample string 4",
  "total": 5.0,
  "subtotal": 6.0,
  "iva": 7.0,
  "fechaRegistro": "sample string 8",
  "tipoComprobante": "sample string 9",
  "emisorRFC": "sample string 10",
  "emisorRazonSocial": "sample string 11",
  "receptorRFC": "sample string 12",
  "receptorRazonSocial": "sample string 13",
  "concepto": "sample string 14",
  "rutaDocumento": "sample string 15",
  "solicitanteRFC": "sample string 16",
  "complemento": {
    "fechaTimbrado": "sample string 1",
    "version": "sample string 2",
    "metodoPago": "sample string 3",
    "formaPago": "sample string 4",
    "usoCFDI": "sample string 5",
    "descuentos": 6.0,
    "ivaTraslado": 7.0,
    "isrTraslado": 8.0,
    "iepsTraslado": 9.0,
    "ivaRetenido": 10.0,
    "isrRetenido": 11.0,
    "iepsRetenido": 12.0,
    "emisorRegimenFiscal": "sample string 13",
    "receptorRegimenFiscal": "sample string 14",
    "druuid": "sample string 15"
  }
}
```
</details>

<a id="modelo-buzoncfdinodosxmldto"></a>
### BuzonCfdiNodosXmlDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `FechaTimbrado` | string |  |
| `Version` | string |  |
| `MetodoPago` | string |  |
| `FormaPago` | string |  |
| `UsoCFDI` | string |  |
| `Descuentos` | decimal number |  |
| `IVATraslado` | decimal number |  |
| `ISRTraslado` | decimal number |  |
| `IEPSTraslado` | decimal number |  |
| `IVARetenido` | decimal number |  |
| `ISRRetenido` | decimal number |  |
| `IEPSRetenido` | decimal number |  |
| `EmisorRegimenFiscal` | string |  |
| `ReceptorRegimenFiscal` | string |  |
| `DRUUID` | string |  |

<a id="modelo-clasificaciondto"></a>
### ClasificacionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |

<a id="modelo-codigopostaldto"></a>
### CodigoPostalDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `CodigoEstado` | string |  |
| `CodigoMunicipio` | string |  |
| `CodigoLocalidad` | string |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Municipio` | [MunicipioDto](#modelo-municipiodto) |  |
| `Localidad` | [LocalidadDto](#modelo-localidaddto) |  |

<a id="modelo-coloniadto"></a>
### ColoniaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |
| `Codigo` | string |  |
| `CodigoPostal` | [CodigoPostalDto](#modelo-codigopostaldto) |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Municipio` | [MunicipioDto](#modelo-municipiodto) |  |
| `Localidad` | [LocalidadDto](#modelo-localidaddto) |  |

<a id="modelo-conciliadordto"></a>
### ConciliadorDto

Body de: [`POST SolicitudCFDI/ValidaEstadoCFDI`](#ep-post-solicitudcfdi-validaestadocfdi)

| Propiedad | Tipo | Notas |
|---|---|---|
| `EnBuzonAddControl` | boolean |  |
| `VinculadoContabilidad` | boolean |  |
| `VigenteAddControl` | boolean |  |
| `CanceladoAddControl` | boolean |  |
| `EnviarAddControl` | boolean |  |
| `CFDICancelado` | string |  |
| `BuzonAddControl` | [BuzonAddControlDto](#modelo-buzonaddcontroldto) |  |
| `tipoComprobanteFinal` | string |  |
| `SiNoBuzonAddControl` | string |  |
| `SiNoVinculadoContabilidad` | string |  |
| `SiNoVigenteAddControl` | string |  |
| `SiNoCanceladoAddControl` | string |  |
| `SiNoEnTablaAddControl` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "enBuzonAddControl": true,
  "vinculadoContabilidad": true,
  "vigenteAddControl": true,
  "canceladoAddControl": true,
  "enviarAddControl": true,
  "cfdiCancelado": "sample string 6",
  "buzonAddControl": {
    "idBuzonXML": 1,
    "tipo": "sample string 2",
    "serie": "sample string 3",
    "folio": "sample string 4",
    "total": 5.0,
    "subtotal": 6.0,
    "iva": 7.0,
    "descuentos": 8.0,
    "fecha": "2026-12-15T16:02:29.7630446-08:00",
    "emisorRFC": "sample string 10",
    "emisorRazonSocial": "sample string 11",
    "concepto": "sample string 12",
    "receptorRFC": "sample string 13",
    "receptorRazonSocial": "sample string 14",
    "uuid": "sample string 15",
    "archivoXML": "sample string 16",
    "tipoComprobante": "sample string 17",
    "cancelado": true,
    "subTipoDeComprobante": "sample string 19",
    "formaPago": "sample string 20",
    "metodoPago": "sample string 21",
    "complemento": {
      "fechaTimbrado": "sample string 1",
      "version": "sample string 2",
      "metodoPago": "sample string 3",
      "formaPago": "sample string 4",
      "usoCFDI": "sample string 5",
      "descuentos": 6.0,
      "ivaTraslado": 7.0,
      "isrTraslado": 8.0,
      "iepsTraslado": 9.0,
      "ivaRetenido": 10.0,
      "isrRetenido": 11.0,
      "iepsRetenido": 12.0,
      "emisorRegimenFiscal": "sample string 13",
      "receptorRegimenFiscal": "sample string 14",
      "druuid": "sample string 15"
    },
    "isFromSat": true,
    "idSat": 23
  },
  "tipoComprobanteFinal": "sample string 17",
  "siNoBuzonAddControl": "Si",
  "siNoVinculadoContabilidad": "Si",
  "siNoVigenteAddControl": "Si",
  "siNoCanceladoAddControl": "Si",
  "siNoEnTablaAddControl": "Si"
}
```
</details>

<a id="modelo-configuracionconexionescrituradto"></a>
### ConfiguracionConexionEscrituraDto

Body de: [`POST ConfiguracionConexion/Agregar`](#ep-post-configuracionconexion-agregar), [`PUT ConfiguracionConexion/Modificar/{id}`](#ep-put-configuracionconexion-modificar-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaRFC` | string |  |
| `Instancia` | string |  |
| `Db` | string |  |
| `Usuario` | string |  |
| `Password` | string |  |
| `RutaBuzonAddControl` | string |  |
| `RutaDescargaMasiva` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaRFC": "sample string 1",
  "instancia": "sample string 2",
  "db": "sample string 3",
  "usuario": "sample string 4",
  "password": "sample string 5",
  "rutaBuzonAddControl": "sample string 6",
  "rutaDescargaMasiva": "sample string 7"
}
```
</details>

<a id="modelo-contratodesglosedto"></a>
### ContratoDesgloseDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `ContratoId` | integer |  |
| `TipoAplicacionBono` | [TipoAplicacionBonoDto](#modelo-tipoaplicacionbonodto) |  |
| `SalarioDiarioIntegrado` | decimal number |  |
| `SueldoBase` | decimal number |  |
| `PensionAlimenticia` | decimal number |  |
| `CreditoInfonavit` | decimal number |  |
| `MercanciaCredito` | decimal number |  |
| `Isr` | decimal number |  |
| `Imss` | decimal number |  |
| `TotalPercepciones` | decimal number |  |
| `TotalDeducciones` | decimal number |  |
| `TotalNegoPagar` | decimal number |  |
| `SalarioDiario` | decimal number |  |
| `PremioAsistencia` | decimal number |  |
| `PremioPuntualidad` | decimal number |  |
| `BonoProductividad` | decimal number |  |
| `SalarioDiarioAdicional` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-contratodesgloseescrituradto"></a>
### ContratoDesgloseEscrituraDto

Body de: [`POST Contratos/{id}/Desglose`](#ep-post-contratos-id-desglose), [`PUT Contratos/{id}/Desglose`](#ep-put-contratos-id-desglose), [`PUT Contratos/{id}/Desglose/SalarioDiarioAdicional`](#ep-put-contratos-id-desglose-salariodiarioadicional)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `ContratoId` | integer | Required |
| `SalarioDiario` | decimal number |  |
| `SalarioDiarioIntegrado` | decimal number |  |
| `PremioAsistencia` | decimal number |  |
| `PremioPuntualidad` | decimal number |  |
| `BonoProductividad` | decimal number |  |
| `TipoAplicacionBonoId` | integer |  |
| `SueldoBase` | decimal number |  |
| `Isr` | decimal number |  |
| `Imss` | decimal number |  |
| `SalarioDiarioAdicional` | decimal number |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "contratoId": 1,
  "salarioDiario": 2.0,
  "salarioDiarioIntegrado": 3.0,
  "premioAsistencia": 4.0,
  "premioPuntualidad": 5.0,
  "bonoProductividad": 6.0,
  "tipoAplicacionBonoId": 1,
  "sueldoBase": 7.0,
  "isr": 8.0,
  "imss": 9.0,
  "salarioDiarioAdicional": 10.0
}
```
</details>

<a id="modelo-contratodto"></a>
### ContratoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Empleado` | [EmpleadoDto](#modelo-empleadodto) |  |
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `FechaBaja` | date |  |
| `CuentaBancaria` | string |  |
| `FormaPago` | [FormaPagoDto](#modelo-formapagodto) |  |
| `Banco` | [BancoDto](#modelo-bancodto) |  |
| `TipoContrato` | [ContratoTipoDto](#modelo-contratotipodto) |  |
| `Departamento` | [DepartamentoDto](#modelo-departamentodto) |  |
| `Puesto` | [PuestoDto](#modelo-puestodto) |  |
| `EsquemaPago` | [EsquemaPagoDto](#modelo-esquemapagodto) |  |
| `Sucursal` | [SucursalDto](#modelo-sucursaldto) |  |
| `Jornada` | [JornadaDto](#modelo-jornadadto) |  |
| `Turno` | [TurnoDto](#modelo-turnodto) |  |
| `BaseCotizacion` | [BaseCotizacionDto](#modelo-basecotizaciondto) |  |
| `Desglose` | [ContratoDesgloseDto](#modelo-contratodesglosedto) |  |
| `RetencionExterna` | [ContratoRetencionExternaDto](#modelo-contratoretencionexternadto) |  |
| `Antiguedad` | integer |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `TipoTrabajador` | [TipoTrabajadorDto](#modelo-tipotrabajadordto) |  |
| `TipoJornada` | [TipoJornadaDto](#modelo-tipojornadadto) |  |
| `TipoPension` | [TipoPensionDto](#modelo-tipopensiondto) |  |
| `Horas` | integer |  |
| `ClaveUbicacion` | string |  |
| `Guia` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-contratoescrituradto"></a>
### ContratoEscrituraDto

Body de: [`PUT Asistencia/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`](#ep-put-asistencia-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid), [`PUT AsistenciaEmpleado/ActualizarCentroCosto/{idUsuario}/AsistenciaId/{AsistenciaId}`](#ep-put-asistenciaempleado-actualizarcentrocosto-idusuario-asistenciaid-asistenciaid), [`POST Contratos`](#ep-post-contratos), [`PUT Contratos/{id}/InfoGeneral`](#ep-put-contratos-id-infogeneral), [`PUT Contratos/{id}/InfoPago`](#ep-put-contratos-id-infopago), [`PUT Contratos/{id}/InfoContratacion`](#ep-put-contratos-id-infocontratacion)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `FechaInicio` | date | Required |
| `FechaFin` | date |  |
| `CuentaBancaria` | string |  |
| `EmpleadoId` | integer | Required |
| `FormaPagoId` | integer |  |
| `BancoId` | integer |  |
| `TipoContratoId` | integer | Required |
| `DepartamentoId` | integer | Required |
| `PuestoId` | integer | Required |
| `SucursalId` | integer | Required |
| `JornadaId` | integer | Required |
| `TurnoId` | integer | Required |
| `EsquemaPagoId` | integer | Required |
| `BaseCotizacionId` | integer | Required |
| `TipoTrabajadorId` | integer | Required |
| `TipoJornadaId` | integer | Required |
| `TipoPensionId` | integer | Required |
| `Horas` | integer | Required |
| `ClaveUbicacion` | string |  |
| `Guia` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "fechaInicio": "2026-12-15T16:02:54.5911648-08:00",
  "fechaFin": "2026-12-15T16:02:54.5911648-08:00",
  "cuentaBancaria": "sample string 2",
  "empleadoId": 3,
  "formaPagoId": 1,
  "bancoId": 1,
  "tipoContratoId": 4,
  "departamentoId": 5,
  "puestoId": 6,
  "sucursalId": 7,
  "jornadaId": 8,
  "turnoId": 9,
  "esquemaPagoId": 10,
  "baseCotizacionId": 11,
  "tipoTrabajadorId": 12,
  "tipoJornadaId": 13,
  "tipoPensionId": 14,
  "horas": 15,
  "claveUbicacion": "sample string 16",
  "guia": "sample string 17"
}
```
</details>

<a id="modelo-contratoretencionexternadto"></a>
### ContratoRetencionExternaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `CreditoInfonavit` | string |  |
| `CreditoFonacot` | string |  |
| `CreditoFamsa` | string |  |
| `PorcentajePensionAlimenticia` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-contratoretencionexternaescrituradto"></a>
### ContratoRetencionExternaEscrituraDto

Body de: [`POST Contratos/{id}/RetencionesExternas`](#ep-post-contratos-id-retencionesexternas), [`PUT Contratos/{id}/RetencionesExternas`](#ep-put-contratos-id-retencionesexternas)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `ContratoId` | integer | Required |
| `CreditoInfonavit` | string |  |
| `CreditoFonacot` | string |  |
| `CreditoFamsa` | string |  |
| `PorcentajePensionAlimenticia` | decimal number | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "contratoId": 2,
  "creditoInfonavit": "sample string 3",
  "creditoFonacot": "sample string 4",
  "creditoFamsa": "sample string 5",
  "porcentajePensionAlimenticia": 6.0
}
```
</details>

<a id="modelo-contratotipodto"></a>
### ContratoTipoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Descripcion` | string |  |
| `Codigo` | string |  |

<a id="modelo-corporativodto"></a>
### CorporativoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Nombre` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-credencialesdto"></a>
### CredencialesDto

Body de: [`POST Auth`](#ep-post-auth)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Email` | string |  |
| `Pass` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "email": "sample string 1",
  "pass": "sample string 2"
}
```
</details>

<a id="modelo-departamentodto"></a>
### DepartamentoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Clave` | string |  |
| `Nombre` | string |  |
| `PadreId` | integer |  |
| `Padre` | [DepartamentoDto](#modelo-departamentodto) |  |
| `NumHijos` | integer |  |
| `Hijos` | Collection of [DepartamentoDto](#modelo-departamentodto) |  |
| `NumEmpleados` | integer |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-departamentoescrituradto"></a>
### DepartamentoEscrituraDto

Body de: [`POST Departamentos`](#ep-post-departamentos), [`PUT Departamentos/{id}`](#ep-put-departamentos-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `Clave` | string | Required |
| `Nombre` | string | Required |
| `PadreId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "clave": "sample string 1",
  "nombre": "sample string 2",
  "padreId": 1
}
```
</details>

<a id="modelo-direcciondto"></a>
### DireccionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `CalleYnumero` | string |  |
| `Colonia` | [ColoniaDto](#modelo-coloniadto) |  |
| `CodigoPostal` | [CodigoPostalDto](#modelo-codigopostaldto) |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Municipio` | [MunicipioDto](#modelo-municipiodto) |  |
| `Localidad` | [LocalidadDto](#modelo-localidaddto) |  |
| `DireccionCompleta` | string |  |

<a id="modelo-empleadodatosmedicosdto"></a>
### EmpleadoDatosMedicosDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `EmpleadoId` | integer |  |
| `Imss` | string |  |
| `UnidadMedicaFamiliar` | integer |  |
| `EmergenciaNombre` | string |  |
| `EmergenciaDireccion` | string |  |
| `EmergenciaTelefono` | string |  |
| `Sangre` | [TipoSangreDto](#modelo-tiposangredto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-empleadodatosmedicosescrituradto"></a>
### EmpleadoDatosMedicosEscrituraDto

Body de: [`POST Empleados/DatosMedicos`](#ep-post-empleados-datosmedicos), [`PUT Empleados/DatosMedicos/{id}`](#ep-put-empleados-datosmedicos-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer | Required |
| `Imss` | string | Required |
| `UnidadMedicaFamiliar` | integer |  |
| `EmergenciaNombre` | string |  |
| `EmergenciaDireccion` | string |  |
| `EmergenciaTelefono` | string |  |
| `SangreId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "imss": "sample string 2",
  "unidadMedicaFamiliar": 1,
  "emergenciaNombre": "sample string 3",
  "emergenciaDireccion": "sample string 4",
  "emergenciaTelefono": "sample string 5",
  "sangreId": 1
}
```
</details>

<a id="modelo-empleadodirecciondto"></a>
### EmpleadoDireccionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `EmpleadoId` | integer |  |
| `CalleYnumero` | string |  |
| `Colonia` | [ColoniaDto](#modelo-coloniadto) |  |
| `CodigoPostal` | [CodigoPostalDto](#modelo-codigopostaldto) |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Municipio` | [MunicipioDto](#modelo-municipiodto) |  |
| `Localidad` | [LocalidadDto](#modelo-localidaddto) |  |
| `DireccionCompleta` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-empleadodireccionescrituradto"></a>
### EmpleadoDireccionEscrituraDto

Body de: [`POST Empleados/Domicilios`](#ep-post-empleados-domicilios), [`PUT Empleados/Domicilios/{id}`](#ep-put-empleados-domicilios-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer | Required |
| `CalleYnumero` | string | Required |
| `CodigoPostalId` | integer | Required |
| `EstadoId` | integer | Required |
| `PaisId` | integer | Required |
| `MunicipioId` | integer | Required |
| `LocalidadId` | integer |  |
| `ColoniaId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "calleYnumero": "sample string 2",
  "codigoPostalId": 3,
  "estadoId": 4,
  "paisId": 5,
  "municipioId": 6,
  "localidadId": 1,
  "coloniaId": 1
}
```
</details>

<a id="modelo-empleadodocumentacionesescrituradto"></a>
### EmpleadoDocumentacionesEscrituraDto

Body de: [`POST Empleados/Documentacion`](#ep-post-empleados-documentacion), [`PUT Empleados/Documentacion/{id}`](#ep-put-empleados-documentacion-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer |  |
| `TipoDocumentoId` | integer |  |
| `Observaciones` | string |  |
| `Documento` | Collection of byte |  |
| `Extension` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "tipoDocumentoId": 2,
  "observaciones": "sample string 3",
  "documento": "QEA=",
  "extension": "sample string 4"
}
```
</details>

<a id="modelo-empleadodto"></a>
### EmpleadoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Clave` | integer |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Email` | string |  |
| `Pass` | string |  |
| `Telefono1` | string |  |
| `Telefono2` | string |  |
| `FechaNacimiento` | date |  |
| `LugarNacimiento` | [DireccionDto](#modelo-direcciondto) |  |
| `Rfc` | string |  |
| `RfcLabora` | string |  |
| `PorcentajeHora` | decimal number |  |
| `Curp` | string |  |
| `EstadoCivil` | [EstadoCivilDto](#modelo-estadocivildto) |  |
| `TipoEmpleado` | [TipoEmpleadoDto](#modelo-tipoempleadodto) |  |
| `RegistroPatronal` | [RegistroPatronalDto](#modelo-registropatronaldto) |  |
| `Regimen` | [RegimenEmpleadoDto](#modelo-regimenempleadodto) |  |
| `Direccion` | [EmpleadoDireccionDto](#modelo-empleadodirecciondto) |  |
| `DatosMedicos` | [EmpleadoDatosMedicosDto](#modelo-empleadodatosmedicosdto) |  |
| `Estudios` | [EstudiosDto](#modelo-estudiosdto) |  |
| `Departamento` | [DepartamentoDto](#modelo-departamentodto) |  |
| `Puesto` | [PuestoDto](#modelo-puestodto) |  |
| `Sucursal` | [SucursalDto](#modelo-sucursaldto) |  |
| `FactorIntegracion` | decimal number |  |
| `Foto` | Collection of byte |  |
| `NombreCompletoConClave` | string |  |
| `Sexo` | [SexoDto](#modelo-sexodto) |  |
| `Nombre` | string |  |
| `ApellidoPaterno` | string |  |
| `ApellidoMaterno` | string |  |
| `NombreCompleto` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-empleadoescrituradto"></a>
### EmpleadoEscrituraDto

Body de: [`POST Empleados`](#ep-post-empleados), [`PUT Empleados/{id}`](#ep-put-empleados-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Clave` | integer | Required |
| `Nombre` | string | Required |
| `ApellidoPaterno` | string | Required |
| `ApellidoMaterno` | string | Required |
| `Email` | string |  |
| `Pass` | string |  |
| `Telefono1` | string |  |
| `Telefono2` | string |  |
| `FechaNacimiento` | date | Required |
| `Rfc` | string | Required |
| `RfcLabora` | string |  |
| `PorcentajeHora` | decimal number |  |
| `Curp` | string | Required |
| `SexoId` | integer | Required |
| `EstadoCivilId` | integer | Required |
| `PaisNacimientoId` | integer | Required |
| `EstadoNacimientoId` | integer | Required |
| `MunicipioNacimientoId` | integer | Required |
| `TipoEmpleadoId` | integer | Required |
| `RegistroPatronalId` | integer | Required |
| `RegimenId` | integer | Required |
| `FactorIntegracion` | decimal number | Required |
| `EstatusId` | integer | Required |
| `Foto` | Collection of byte |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "clave": 1,
  "nombre": "sample string 2",
  "apellidoPaterno": "sample string 3",
  "apellidoMaterno": "sample string 4",
  "email": "sample string 5",
  "pass": "sample string 6",
  "telefono1": "sample string 7",
  "telefono2": "sample string 8",
  "fechaNacimiento": "2026-12-15T16:00:58.3009909-08:00",
  "rfc": "sample string 10",
  "rfcLabora": "sample string 11",
  "porcentajeHora": 12.0,
  "curp": "sample string 13",
  "sexoId": 14,
  "estadoCivilId": 15,
  "paisNacimientoId": 16,
  "estadoNacimientoId": 17,
  "municipioNacimientoId": 18,
  "tipoEmpleadoId": 19,
  "registroPatronalId": 20,
  "regimenId": 21,
  "factorIntegracion": 22.0,
  "estatusId": 23,
  "foto": "QEA="
}
```
</details>

<a id="modelo-empleadoestudiosescrituradto"></a>
### EmpleadoEstudiosEscrituraDto

Body de: [`POST Empleados/Estudios`](#ep-post-empleados-estudios), [`PUT Empleados/Estudios/{id}`](#ep-put-empleados-estudios-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer | Required |
| `NivelEstudiosId` | integer | Required |
| `ProfesionId` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "nivelEstudiosId": 2,
  "profesionId": 3
}
```
</details>

<a id="modelo-empleadomovimientoescrituradto"></a>
### EmpleadoMovimientoEscrituraDto

Body de: [`POST Empleados/Movimientos`](#ep-post-empleados-movimientos), [`PUT Empleados/Movimientos/{id}`](#ep-put-empleados-movimientos-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer |  |
| `TipoMovimientoId` | integer |  |
| `FechaMovimiento` | date |  |
| `FolioIncapacidad` | string |  |
| `SdiAportacionVoluntaria` | decimal number |  |
| `Dias` | integer |  |
| `FechaTermino` | date |  |
| `PorcentajeIncapacidad` | decimal number |  |
| `RamaIncapacidadId` | integer |  |
| `TipoRiesgoId` | integer |  |
| `SecuelaConsecuenciaId` | integer |  |
| `ControlIncapacidadId` | integer |  |
| `TipoCausaBajaId` | integer |  |
| `Automatico` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "tipoMovimientoId": 2,
  "fechaMovimiento": "2026-12-15T16:05:17.8294785-08:00",
  "folioIncapacidad": "sample string 4",
  "sdiAportacionVoluntaria": 5.0,
  "dias": 6,
  "fechaTermino": "2026-12-15T16:05:17.8294785-08:00",
  "porcentajeIncapacidad": 1.0,
  "ramaIncapacidadId": 1,
  "tipoRiesgoId": 1,
  "secuelaConsecuenciaId": 1,
  "controlIncapacidadId": 1,
  "tipoCausaBajaId": 1,
  "automatico": true
}
```
</details>

<a id="modelo-empleadosubcontratacionescrituradto"></a>
### EmpleadoSubcontratacionEscrituraDto

Body de: [`PUT Empleados/{id}/Subcontratacion`](#ep-put-empleados-id-subcontratacion)

| Propiedad | Tipo | Notas |
|---|---|---|
| `RfcLabora` | string |  |
| `PorcentajeHora` | decimal number |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "rfcLabora": "sample string 1",
  "porcentajeHora": 2.0
}
```
</details>

<a id="modelo-empresacorreoescrituradto"></a>
### EmpresaCorreoEscrituraDto

Body de: [`POST Empresas/Correos`](#ep-post-empresas-correos), [`PUT Empresas/{id}/Correos`](#ep-put-empresas-id-correos)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer | Required |
| `Smtp` | string | Required |
| `Usuario` | string | Required |
| `Password` | string |  |
| `Puerto` | integer | Required |
| `RequiredSsl` | boolean | Required |
| `RequiredAuthentication` | boolean | Required |
| `IsPassRequired` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "smtp": "sample string 2",
  "usuario": "sample string 3",
  "password": "sample string 4",
  "puerto": 5,
  "requiredSsl": true,
  "requiredAuthentication": true,
  "isPassRequired": false
}
```
</details>

<a id="modelo-empresadto"></a>
### EmpresaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `NombreComercial` | string |  |
| `RazonSocial` | string |  |
| `Rfc` | string |  |
| `LogoByte` | Collection of byte |  |
| `RegimenFiscal` | [RegimenFiscalDto](#modelo-regimenfiscaldto) |  |
| `Direccion` | [DireccionDto](#modelo-direcciondto) |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `FactorIntegracion` | decimal number |  |
| `CalculaIsr` | boolean |  |
| `CalculaImss` | boolean |  |
| `CalculaBonoEnImss` | boolean |  |
| `EnvioNucleoNomina` | integer |  |
| `UmaExenta` | integer |  |
| `DiaAguinaldo` | integer |  |
| `DiaSalario` | integer |  |
| `PorcentajePrimaVacacional` | decimal number |  |
| `UmaExentaPtu` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-empresaescrituradto"></a>
### EmpresaEscrituraDto

Body de: [`POST Empresas`](#ep-post-empresas), [`PUT Empresas/{id}`](#ep-put-empresas-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer | Required |
| `NombreComercial` | string | Required |
| `RazonSocial` | string | Required |
| `Rfc` | string | Required |
| `LogoByte` | Collection of byte | Required |
| `RegimenFiscalId` | integer | Required |
| `CalleYnumero` | string | Required |
| `CodigoPostalId` | integer | Required |
| `EstadoId` | integer | Required |
| `PaisId` | integer | Required |
| `MunicipioId` | integer | Required |
| `LocalidadId` | integer |  |
| `ColoniaId` | integer |  |
| `FactorIntegracion` | decimal number |  |
| `CalculaIsr` | boolean |  |
| `CalculaImss` | boolean |  |
| `CalculaBonoEnImss` | boolean |  |
| `EnvioNucleoNomina` | integer |  |
| `UmaExenta` | integer |  |
| `DiaAguinaldo` | integer |  |
| `DiaSalario` | integer |  |
| `PorcentajePrimaVacacional` | decimal number |  |
| `UmaExentaPtu` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "nombreComercial": "sample string 1",
  "razonSocial": "sample string 2",
  "rfc": "sample string 3",
  "logoByte": "QEA=",
  "regimenFiscalId": 4,
  "calleYnumero": "sample string 5",
  "codigoPostalId": 6,
  "estadoId": 7,
  "paisId": 8,
  "municipioId": 9,
  "localidadId": 1,
  "coloniaId": 1,
  "factorIntegracion": 1.0,
  "calculaIsr": true,
  "calculaImss": true,
  "calculaBonoEnImss": true,
  "envioNucleoNomina": 1,
  "umaExenta": 1,
  "diaAguinaldo": 1,
  "diaSalario": 1,
  "porcentajePrimaVacacional": 1.0,
  "umaExentaPtu": 1
}
```
</details>

<a id="modelo-empresafielescrituradto"></a>
### EmpresaFielEscrituraDto

Body de: [`POST Empresas/Fiel`](#ep-post-empresas-fiel), [`PUT Empresas/{id}/Fiel`](#ep-put-empresas-id-fiel)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `RutaCer` | Collection of byte |  |
| `RutaKey` | Collection of byte |  |
| `PassFiel` | string |  |
| `Ciec` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "rutaCer": "QEA=",
  "rutaKey": "QEA=",
  "passFiel": "sample string 2",
  "ciec": "sample string 3"
}
```
</details>

<a id="modelo-empresatimbradoescrituradto"></a>
### EmpresaTimbradoEscrituraDto

Body de: [`POST Empresas/Timbrado`](#ep-post-empresas-timbrado), [`PUT Empresas/{id}/Timbrado`](#ep-put-empresas-id-timbrado)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `ProveedorTimbradoId` | integer |  |
| `UsuarioProveedorTimbrado` | string |  |
| `PassProveedorTimbrado` | string |  |
| `UsuarioTestProveedorTimbrado` | string |  |
| `PassTestProveedorTimbrado` | string |  |
| `SerieCfdi` | string |  |
| `FolioCfdi` | string |  |
| `PassCfdi` | string |  |
| `CertificadoFile` | Collection of byte |  |
| `KerFile` | Collection of byte |  |
| `TestTimbrado` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "proveedorTimbradoId": 2,
  "usuarioProveedorTimbrado": "sample string 3",
  "passProveedorTimbrado": "sample string 4",
  "usuarioTestProveedorTimbrado": "sample string 5",
  "passTestProveedorTimbrado": "sample string 6",
  "serieCfdi": "sample string 7",
  "folioCfdi": "sample string 8",
  "passCfdi": "sample string 9",
  "certificadoFile": "QEA=",
  "kerFile": "QEA=",
  "testTimbrado": true
}
```
</details>

<a id="modelo-esquemapagodto"></a>
### EsquemaPagoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `SalarioMensual` | decimal number |  |
| `Percepcion15Dias` | decimal number |  |
| `PercepcionMensualBriuta` | decimal number |  |
| `Puesto` | [PuestoDto](#modelo-puestodto) |  |
| `Clasificacion` | [ClasificacionDto](#modelo-clasificaciondto) |  |
| `Categoria` | string |  |
| `Dias` | decimal number |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `EsAsimilado` | boolean |  |
| `SalarioDiarioIntegrado` | decimal number |  |
| `SueldoBase` | decimal number |  |
| `PensionAlimenticia` | decimal number |  |
| `CreditoInfonavit` | decimal number |  |
| `MercanciaCredito` | decimal number |  |
| `Isr` | decimal number |  |
| `Imss` | decimal number |  |
| `TotalPercepciones` | decimal number |  |
| `TotalDeducciones` | decimal number |  |
| `TotalNegoPagar` | decimal number |  |
| `SalarioDiario` | decimal number |  |
| `PremioAsistencia` | decimal number |  |
| `PremioPuntualidad` | decimal number |  |
| `BonoProductividad` | decimal number |  |
| `SalarioDiarioAdicional` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-esquemapagoescrituradto"></a>
### EsquemaPagoEscrituraDto

Body de: [`POST EsquemasPago`](#ep-post-esquemaspago)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `PuestoId` | integer |  |
| `ClasificacionId` | integer |  |
| `Categoria` | string |  |
| `Dias` | decimal number |  |
| `SalarioDiario` | decimal number |  |
| `PremioAsistencia` | decimal number |  |
| `PremioPuntualidad` | decimal number |  |
| `BonoProductividad` | decimal number |  |
| `SalarioDiarioAdicional` | decimal number |  |
| `EsAsimilado` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "puestoId": 2,
  "clasificacionId": 1,
  "categoria": "sample string 3",
  "dias": 4.0,
  "salarioDiario": 5.0,
  "premioAsistencia": 6.0,
  "premioPuntualidad": 7.0,
  "bonoProductividad": 1.0,
  "salarioDiarioAdicional": 8.0,
  "esAsimilado": true
}
```
</details>

<a id="modelo-estadocivildto"></a>
### EstadoCivilDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-estadodto"></a>
### EstadoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |
| `Codigo` | string |  |
| `CodigoPais` | string |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |
| `Clave` | string |  |

<a id="modelo-estatus"></a>
### Estatus

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |
| `Enumerable` | [EstatusEnum](#modelo-estatusenum) |  |

<a id="modelo-estatusenum"></a>
### EstatusEnum

| Nombre | Valor |
|---|---|
| `Cerrado` | `3000` |
| `Reintegrado` | `100` |
| `Activo` | `1` |
| `Eliminado` | `-1` |
| `Inactivo` | `-2` |
| `DadoDeBaja` | `-100` |
| `Finiquitado` | `-200` |
| `Vencido` | `-5000` |
| `PorVencer` | `-5001` |

<a id="modelo-estudiosdto"></a>
### EstudiosDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `NivelEstudio` | [NivelEstudioDto](#modelo-nivelestudiodto) |  |
| `Profesion` | [ProfesionDto](#modelo-profesiondto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-formapagodto"></a>
### FormaPagoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `Bancarizado` | string |  |
| `NumeroOperacion` | string |  |
| `RfcEmisorCuentaOrdenante` | string |  |
| `CuentaOrdenante` | string |  |
| `PatronParaCuentaOrdenante` | string |  |
| `RfcEmisorCuentaBeneficiario` | string |  |
| `CuentaBeneficiario` | string |  |
| `PatronCuentaBeneficiario` | string |  |
| `TipoCadenaPago` | string |  |
| `NombreBancoEmisorCuentaOrdenanteExtranjero` | string |  |

<a id="modelo-formatodatosfiscalespdfdto"></a>
### FormatoDatosFiscalesPdfDto

Body de: [`POST Formatos/Nomina/Recibo`](#ep-post-formatos-nomina-recibo), [`POST Formatos/Nomina/Extraordinaria/Recibo`](#ep-post-formatos-nomina-extraordinaria-recibo), [`POST Formatos/Nomina/Ptu/Recibo`](#ep-post-formatos-nomina-ptu-recibo), [`POST Formatos/Nomina/Finiquito/Recibo`](#ep-post-formatos-nomina-finiquito-recibo), [`POST Formatos/Nomina/PrimaAntiguedad/Recibo`](#ep-post-formatos-nomina-primaantiguedad-recibo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `LugarEmision` | string |  |
| `MetodoPago` | string |  |
| `CertificadoEmisor` | string |  |
| `SelloEmisor` | string |  |
| `Certificado` | string |  |
| `FechaTimbrado` | string |  |
| `NoCertificadoSat` | string |  |
| `SelloCFD` | string |  |
| `FolioFiscal` | string |  |
| `IncidenciaId` | integer |  |
| `empresaId` | integer |  |
| `UUID` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "lugarEmision": "sample string 1",
  "metodoPago": "sample string 2",
  "certificadoEmisor": "sample string 3",
  "selloEmisor": "sample string 4",
  "certificado": "sample string 5",
  "fechaTimbrado": "sample string 6",
  "noCertificadoSat": "sample string 7",
  "selloCFD": "sample string 8",
  "folioFiscal": "sample string 9",
  "incidenciaId": 10,
  "empresaId": 11,
  "uuid": "sample string 12"
}
```
</details>

<a id="modelo-httpcontent"></a>
### HttpContent

| Propiedad | Tipo | Notas |
|---|---|---|
| `Headers` | Collection of Object |  |

<a id="modelo-httpmethod"></a>
### HttpMethod

| Propiedad | Tipo | Notas |
|---|---|---|
| `Method` | string |  |

<a id="modelo-httprequestmessage"></a>
### HttpRequestMessage

| Propiedad | Tipo | Notas |
|---|---|---|
| `Version` | [Version](#modelo-version) |  |
| `Content` | [HttpContent](#modelo-httpcontent) |  |
| `Method` | [HttpMethod](#modelo-httpmethod) |  |
| `RequestUri` | URI |  |
| `Headers` | Collection of Object |  |
| `Properties` | Dictionary of string [key] and Object [value] |  |

<a id="modelo-httpresponsemessage"></a>
### HttpResponseMessage

| Propiedad | Tipo | Notas |
|---|---|---|
| `Version` | [Version](#modelo-version) |  |
| `Content` | [HttpContent](#modelo-httpcontent) |  |
| `StatusCode` | [HttpStatusCode](#modelo-httpstatuscode) |  |
| `ReasonPhrase` | string |  |
| `Headers` | Collection of Object |  |
| `RequestMessage` | [HttpRequestMessage](#modelo-httprequestmessage) |  |
| `IsSuccessStatusCode` | boolean |  |

<a id="modelo-httpstatuscode"></a>
### HttpStatusCode

| Nombre | Valor |
|---|---|
| `Continue` | `100` |
| `SwitchingProtocols` | `101` |
| `OK` | `200` |
| `Created` | `201` |
| `Accepted` | `202` |
| `NonAuthoritativeInformation` | `203` |
| `NoContent` | `204` |
| `ResetContent` | `205` |
| `PartialContent` | `206` |
| `MultipleChoices` | `300` |
| `Ambiguous` | `300` |
| `MovedPermanently` | `301` |
| `Moved` | `301` |
| `Found` | `302` |
| `Redirect` | `302` |
| `SeeOther` | `303` |
| `RedirectMethod` | `303` |
| `NotModified` | `304` |
| `UseProxy` | `305` |
| `Unused` | `306` |
| `TemporaryRedirect` | `307` |
| `RedirectKeepVerb` | `307` |
| `BadRequest` | `400` |
| `Unauthorized` | `401` |
| `PaymentRequired` | `402` |
| `Forbidden` | `403` |
| `NotFound` | `404` |
| `MethodNotAllowed` | `405` |
| `NotAcceptable` | `406` |
| `ProxyAuthenticationRequired` | `407` |
| `RequestTimeout` | `408` |
| `Conflict` | `409` |
| `Gone` | `410` |
| `LengthRequired` | `411` |
| `PreconditionFailed` | `412` |
| `RequestEntityTooLarge` | `413` |
| `RequestUriTooLong` | `414` |
| `UnsupportedMediaType` | `415` |
| `RequestedRangeNotSatisfiable` | `416` |
| `ExpectationFailed` | `417` |
| `UpgradeRequired` | `426` |
| `InternalServerError` | `500` |
| `NotImplemented` | `501` |
| `BadGateway` | `502` |
| `ServiceUnavailable` | `503` |
| `GatewayTimeout` | `504` |
| `HttpVersionNotSupported` | `505` |

<a id="modelo-ihttpactionresult"></a>
### IHttpActionResult

*(sin propiedades publicadas)*

<a id="modelo-iclocktransactiondto"></a>
### IclockTransactionDto

Body de: [`POST iclock/asistencia`](#ep-post-iclock-asistencia)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpCode` | integer |  |
| `TerminalSn` | string |  |
| `VerifyType` | integer |  |
| `FechaHora` | date |  |
| `PunchState` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empCode": 2,
  "terminalSn": "sample string 3",
  "verifyType": 1,
  "fechaHora": "2026-12-15T16:02:50.9036685-08:00",
  "punchState": "sample string 5"
}
```
</details>

<a id="modelo-incidenciafiniquitoescrituradto"></a>
### IncidenciaFiniquitoEscrituraDto

Body de: [`POST Finiquito/Incidencias/{corporativoId}`](#ep-post-finiquito-incidencias-corporativoid), [`PUT Finiquito/Incidencias/Recibo`](#ep-put-finiquito-incidencias-recibo), [`PUT Finiquito/Incidencias/Recibo/PrimaAntiguedad`](#ep-put-finiquito-incidencias-recibo-primaantiguedad)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `ContratoId` | integer | Required |
| `ContratoDesgloseId` | integer |  |
| `FormaPagoId` | integer |  |
| `SdiId` | integer | Required |
| `Aguinaldo` | decimal number |  |
| `Vacaciones` | decimal number |  |
| `PrimaVacacional` | decimal number |  |
| `PrimaAntiguedad` | decimal number |  |
| `TotalFiniquito` | decimal number |  |
| `MontoExento` | decimal number |  |
| `FiniquitoGravable` | decimal number |  |
| `ISR` | decimal number |  |
| `RutaXml` | string |  |
| `RutaPdf` | string |  |
| `UUID` | string |  |
| `PrimaAntiguedaGravable` | decimal number |  |
| `IsrPrimaAntiguedad` | decimal number |  |
| `RutaXmlPrimaAntiguedad` | string |  |
| `RutaPdfPrimaAntiguedad` | string |  |
| `UUIDPrimaAntiguedad` | string |  |
| `FileXml` | string |  |
| `FilePdf` | string |  |
| `FilePrimaAntiguedadXml` | string |  |
| `FilePrimaAntiguedadPdf` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "contratoId": 1,
  "contratoDesgloseId": 1,
  "formaPagoId": 2,
  "sdiId": 3,
  "aguinaldo": 1.0,
  "vacaciones": 1.0,
  "primaVacacional": 1.0,
  "primaAntiguedad": 1.0,
  "totalFiniquito": 1.0,
  "montoExento": 1.0,
  "finiquitoGravable": 1.0,
  "isr": 1.0,
  "rutaXml": "sample string 4",
  "rutaPdf": "sample string 5",
  "uuid": "sample string 6",
  "primaAntiguedaGravable": 1.0,
  "isrPrimaAntiguedad": 1.0,
  "rutaXmlPrimaAntiguedad": "sample string 7",
  "rutaPdfPrimaAntiguedad": "sample string 8",
  "uuidPrimaAntiguedad": "sample string 9",
  "fileXml": "sample string 10",
  "filePdf": "sample string 11",
  "filePrimaAntiguedadXml": "sample string 12",
  "filePrimaAntiguedadPdf": "sample string 13"
}
```
</details>

<a id="modelo-jornadadto"></a>
### JornadaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |

<a id="modelo-localidaddto"></a>
### LocalidadDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `CodigoEstado` | string |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |

<a id="modelo-logescrituradto"></a>
### LogEscrituraDto

Body de: [`POST Log`](#ep-post-log)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `RegistroId` | integer |  |
| `Modulo` | string |  |
| `Accion` | [AccionesEnum](#modelo-accionesenum) |  |
| `Descripcion` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "registroId": 1,
  "modulo": "sample string 2",
  "accion": 1,
  "descripcion": "sample string 3"
}
```
</details>

<a id="modelo-municipiodto"></a>
### MunicipioDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `CodigoEstado` | string |  |
| `Estado` | [EstadoDto](#modelo-estadodto) |  |
| `Pais` | [PaisDto](#modelo-paisdto) |  |

<a id="modelo-nivelestudiodto"></a>
### NivelEstudioDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-nominacalculosdto"></a>
### NominaCalculosDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Empleados` | integer |  |
| `Retardos` | integer |  |
| `Faltas` | integer |  |
| `Vacaciones` | integer |  |
| `Incapacidad` | integer |  |
| `PrimaDominical` | integer |  |
| `DescansoLaborado` | integer |  |
| `Festivo` | integer |  |
| `HorasExtra` | integer |  |
| `Percepciones` | decimal number |  |
| `Deducciones` | decimal number |  |
| `NetoPagar` | decimal number |  |

<a id="modelo-nominacatalogodto"></a>
### NominaCatalogoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Descripcion` | string |  |
| `Periodicidad` | [PeriodicidadDto](#modelo-periodicidaddto) |  |
| `FechaArranque` | date |  |
| `TarifaFactorSeptimoDia` | [TarifaFactorProporcionSeptimoDiaDto](#modelo-tarifafactorproporcionseptimodiadto) |  |
| `FactorProporcionSeptimoDia` | decimal number |  |
| `ControlAsistenciaMensual` | boolean |  |
| `ControlAsistenciaMensualTexto` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominacatalogoescrituradto"></a>
### NominaCatalogoEscrituraDto

Body de: [`POST Nomina/Catalogo`](#ep-post-nomina-catalogo), [`PUT Nomina/Catalogo/{id}`](#ep-put-nomina-catalogo-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer | Required |
| `Descripcion` | string | Required |
| `PeriodicidadId` | integer | Required |
| `FechaArranque` | date |  |
| `TarifaFactorSeptimoDia` | integer |  |
| `FactorProporcionSeptimoDia` | decimal number |  |
| `ControlAsistenciaMensual` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "descripcion": "sample string 2",
  "periodicidadId": 3,
  "fechaArranque": "2026-12-15T16:02:03.941962-08:00",
  "tarifaFactorSeptimoDia": 4,
  "factorProporcionSeptimoDia": 5.0,
  "controlAsistenciaMensual": true
}
```
</details>

<a id="modelo-nominadto"></a>
### NominaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `Periodicidad` | [PeriodicidadDto](#modelo-periodicidaddto) |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `NominaCatalogo` | [NominaCatalogoDto](#modelo-nominacatalogodto) |  |
| `Descripcion` | string |  |
| `Parametros` | [NominaParametrosDto](#modelo-nominaparametrosdto) |  |
| `Calculos` | [NominaCalculosDto](#modelo-nominacalculosdto) |  |
| `Timbrado` | string |  |
| `IsSpecial` | boolean |  |
| `DiasLaborales` | decimal number |  |
| `IsFirstFortnight` | boolean |  |
| `DiasMes` | decimal number |  |
| `FactorMensual` | decimal number |  |
| `DisplayText` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaescrituradto"></a>
### NominaEscrituraDto

Body de: [`POST Nomina`](#ep-post-nomina)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `FechaInicio` | date | Required |
| `FechaFin` | date | Required |
| `PeriodicidadId` | integer |  |
| `EmpresaId` | integer | Required |
| `Descripcion` | string |  |
| `NominaCatalogoId` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "fechaInicio": "2026-12-15T16:02:02.6763354-08:00",
  "fechaFin": "2026-12-15T16:02:02.6763354-08:00",
  "periodicidadId": 1,
  "empresaId": 3,
  "descripcion": "sample string 4",
  "nominaCatalogoId": 5
}
```
</details>

<a id="modelo-nominaextraordinariadto"></a>
### NominaExtraordinariaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `Periodicidad` | [PeriodicidadDto](#modelo-periodicidaddto) |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Descripcion` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaextraordinariaescrituradto"></a>
### NominaExtraordinariaEscrituraDto

Body de: [`POST Nomina/Extraordinaria`](#ep-post-nomina-extraordinaria)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `FechaInicio` | date | Required |
| `FechaFin` | date | Required |
| `PeriodicidadId` | integer |  |
| `EmpresaId` | integer | Required |
| `Descripcion` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "fechaInicio": "2026-12-15T16:02:05.1763363-08:00",
  "fechaFin": "2026-12-15T16:02:05.1763363-08:00",
  "periodicidadId": 1,
  "empresaId": 3,
  "descripcion": "sample string 4"
}
```
</details>

<a id="modelo-nominaincidenciacalculosdto"></a>
### NominaIncidenciaCalculosDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Percepciones` | decimal number |  |
| `Deducciones` | decimal number |  |
| `OtrosPagos` | decimal number |  |
| `NetoPagar` | decimal number |  |

<a id="modelo-nominaincidenciadto"></a>
### NominaIncidenciaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Nomina` | [NominaDto](#modelo-nominadto) |  |
| `Contrato` | [ContratoDto](#modelo-contratodto) |  |
| `Calculos` | [NominaIncidenciaCalculosDto](#modelo-nominaincidenciacalculosdto) |  |
| `Sdi` | [NominaSdiDto](#modelo-nominasdidto) |  |
| `FormaPago` | [FormaPagoDto](#modelo-formapagodto) |  |
| `SalarioAjustado` | decimal number |  |
| `PorcentajeBono` | decimal number |  |
| `Retardos` | integer |  |
| `PermisosConGoce` | integer |  |
| `PermisosSinGoce` | integer |  |
| `Faltas` | integer |  |
| `Vacaciones` | integer |  |
| `Incapacidad` | integer |  |
| `PrimaDominical` | integer |  |
| `DescansoLaborado` | integer |  |
| `Festivo` | integer |  |
| `HorasExtra` | integer |  |
| `Gratificacion` | decimal number |  |
| `DiasLaborados` | decimal number |  |
| `DiasLaboradosReales` | decimal number |  |
| `NominaCatalogo` | [NominaCatalogoDto](#modelo-nominacatalogodto) |  |
| `Sueldo` | decimal number |  |
| `OtrasPercepciones` | decimal number |  |
| `PagoSeptimoDia` | decimal number |  |
| `IsrCalculo` | decimal number |  |
| `ImssCalculo` | decimal number |  |
| `subsidioCalculo` | decimal number |  |
| `OtrasDeducciones` | decimal number |  |
| `PerDed` | string |  |
| `DescripcionPerDed` | string |  |
| `Monto` | decimal number |  |
| `Recibo` | [NominaReciboDto](#modelo-nominarecibodto) |  |
| `Total` | decimal number |  |
| `InfonavitCalculo` | decimal number |  |
| `DiasPeriodoNomina` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaincidenciaescrituradto"></a>
### NominaIncidenciaEscrituraDto

Body de: [`POST Nomina/Incidencias/{corporativoId}`](#ep-post-nomina-incidencias-corporativoid), [`PUT Nomina/Incidencias/{id}`](#ep-put-nomina-incidencias-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaId` | integer | Required |
| `ContratoId` | integer | Required |
| `ContratoDesgloseId` | integer |  |
| `ContratoRetencionesExternasId` | integer |  |
| `FormaPagoId` | integer |  |
| `SdiId` | integer | Required |
| `TarifaIsrMensual` | integer |  |
| `TarifaSubsidioMensual` | integer |  |
| `TarifaFactorIntegracionId` | integer |  |
| `SalarioAjustado` | decimal number |  |
| `PorcentajeBono` | decimal number |  |
| `Retardos` | integer |  |
| `PermisoConGoce` | integer |  |
| `PermisoSinGoce` | integer |  |
| `Faltas` | integer |  |
| `Vacaciones` | integer |  |
| `Incapacidad` | integer |  |
| `PrimaDominical` | integer |  |
| `DescansoLaborado` | integer |  |
| `Festivo` | integer |  |
| `HorasExtra` | integer |  |
| `Gratificacion` | decimal number |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaId": 1,
  "contratoId": 2,
  "contratoDesgloseId": 1,
  "contratoRetencionesExternasId": 1,
  "formaPagoId": 3,
  "sdiId": 4,
  "tarifaIsrMensual": 5,
  "tarifaSubsidioMensual": 6,
  "tarifaFactorIntegracionId": 7,
  "salarioAjustado": 1.0,
  "porcentajeBono": 1.0,
  "retardos": 1,
  "permisoConGoce": 1,
  "permisoSinGoce": 1,
  "faltas": 1,
  "vacaciones": 1,
  "incapacidad": 1,
  "primaDominical": 1,
  "descansoLaborado": 1,
  "festivo": 1,
  "horasExtra": 1,
  "gratificacion": 1.0
}
```
</details>

<a id="modelo-nominaincidenciaextraordinariadto"></a>
### NominaIncidenciaExtraordinariaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Nomina` | [NominaExtraordinariaDto](#modelo-nominaextraordinariadto) |  |
| `Contrato` | [ContratoDto](#modelo-contratodto) |  |
| `Sdi` | [NominaSdiDto](#modelo-nominasdidto) |  |
| `FormaPago` | [FormaPagoDto](#modelo-formapagodto) |  |
| `DiasCalculo` | integer |  |
| `SalarioAjustado` | decimal number |  |
| `Faltas` | integer |  |
| `Aguinaldo` | decimal number |  |
| `AguinaldoGravado` | decimal number |  |
| `ISR` | decimal number |  |
| `RutaXml` | string |  |
| `RutaPdf` | string |  |
| `UUID` | string |  |
| `FileXml` | string |  |
| `FilePdf` | string |  |
| `ImporteRecibir` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaincidenciaextraordinariaescrituradto"></a>
### NominaIncidenciaExtraordinariaEscrituraDto

Body de: [`POST Nomina/Incidencias/Extraordinarias/{corporativoId}`](#ep-post-nomina-incidencias-extraordinarias-corporativoid), [`PUT Nomina/Incidencias/Extraordinarias/Recibo`](#ep-put-nomina-incidencias-extraordinarias-recibo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaId` | integer | Required |
| `ContratoId` | integer | Required |
| `ContratoDesgloseId` | integer |  |
| `FormaPagoId` | integer |  |
| `DiasCalculo` | integer |  |
| `SdiId` | integer | Required |
| `SalarioAjustado` | decimal number |  |
| `Faltas` | integer |  |
| `Aguinaldo` | decimal number |  |
| `AguinaldoGravado` | decimal number |  |
| `ISR` | decimal number |  |
| `RutaXml` | string |  |
| `RutaPdf` | string |  |
| `UUID` | string |  |
| `FileXml` | string |  |
| `FilePdf` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaId": 1,
  "contratoId": 2,
  "contratoDesgloseId": 1,
  "formaPagoId": 3,
  "diasCalculo": 1,
  "sdiId": 4,
  "salarioAjustado": 1.0,
  "faltas": 1,
  "aguinaldo": 1.0,
  "aguinaldoGravado": 1.0,
  "isr": 1.0,
  "rutaXml": "sample string 5",
  "rutaPdf": "sample string 6",
  "uuid": "sample string 7",
  "fileXml": "sample string 8",
  "filePdf": "sample string 9"
}
```
</details>

<a id="modelo-nominaincidenciapdescrituradto"></a>
### NominaIncidenciaPdEscrituraDto

Body de: [`POST Nomina/PerDed/Corporativo/{corporativoId}`](#ep-post-nomina-perded-corporativo-corporativoid), [`PUT Nomina/PerDed/{id}`](#ep-put-nomina-perded-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaIncidenciaId` | integer | Required |
| `PercepcionDeduccionId` | integer | Required |
| `TarifaIsrMensual` | integer |  |
| `TarifaSubsidioMensual` | integer |  |
| `TarifaSubsidioQuincenal` | integer |  |
| `TarifaSubsidioSemanal` | integer |  |
| `TarifaFactorIntegracionId` | integer |  |
| `Monto` | decimal number | Required |
| `Descripcion` | string |  |
| `TipoMovimiento` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaIncidenciaId": 1,
  "percepcionDeduccionId": 2,
  "tarifaIsrMensual": 1,
  "tarifaSubsidioMensual": 1,
  "tarifaSubsidioQuincenal": 1,
  "tarifaSubsidioSemanal": 1,
  "tarifaFactorIntegracionId": 1,
  "monto": 3.0,
  "descripcion": "sample string 4",
  "tipoMovimiento": 5
}
```
</details>

<a id="modelo-nominaincidenciaproyescrituradto"></a>
### NominaIncidenciaProyEscrituraDto

Body de: [`POST NominaIncidenciaProy`](#ep-post-nominaincidenciaproy), [`POST NominaIncidenciaProyDemo`](#ep-post-nominaincidenciaproydemo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `EmpresaRFC` | string |  |
| `NominaId` | integer |  |
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `Sucursal` | string |  |
| `Sueldos` | decimal number |  |
| `OtrasPercepciones` | decimal number |  |
| `ISR` | decimal number |  |
| `Subsidio` | decimal number |  |
| `IMSS` | decimal number |  |
| `OtrasDeducciones` | decimal number |  |
| `Neto` | decimal number |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "empresaRFC": "sample string 1",
  "nominaId": 2,
  "fechaInicio": "2026-12-15T16:02:17.4868012-08:00",
  "fechaFin": "2026-12-15T16:02:17.4868012-08:00",
  "sucursal": "sample string 5",
  "sueldos": 6.0,
  "otrasPercepciones": 7.0,
  "isr": 8.0,
  "subsidio": 9.0,
  "imss": 10.0,
  "otrasDeducciones": 11.0,
  "neto": 12.0
}
```
</details>

<a id="modelo-nominaincidenciaptudto"></a>
### NominaIncidenciaPtuDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Nomina` | [NominaPtuDto](#modelo-nominaptudto) |  |
| `Contrato` | [ContratoDto](#modelo-contratodto) |  |
| `Sdi` | [NominaSdiDto](#modelo-nominasdidto) |  |
| `FormaPago` | [FormaPagoDto](#modelo-formapagodto) |  |
| `DiasCalculo` | integer |  |
| `Faltas` | integer |  |
| `SalarioAnual` | decimal number |  |
| `DiasAnual` | integer |  |
| `PtuDias` | decimal number |  |
| `PtuSalarios` | decimal number |  |
| `ISR` | decimal number |  |
| `RutaXml` | string |  |
| `RutaPdf` | string |  |
| `UUID` | string |  |
| `FileXml` | string |  |
| `FilePdf` | string |  |
| `PtuTotal` | decimal number |  |
| `PtuImporteAPagar` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaincidenciaptuescrituradto"></a>
### NominaIncidenciaPtuEscrituraDto

Body de: [`POST Nomina/Incidencias/Ptus/{corporativoId}`](#ep-post-nomina-incidencias-ptus-corporativoid), [`PUT Nomina/Incidencias/Ptus/{id}`](#ep-put-nomina-incidencias-ptus-id), [`PUT Nomina/Incidencias/Ptus/Recibo`](#ep-put-nomina-incidencias-ptus-recibo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaId` | integer | Required |
| `ContratoId` | integer | Required |
| `ContratoDesgloseId` | integer |  |
| `FormaPagoId` | integer |  |
| `SdiId` | integer | Required |
| `DiasCalculo` | integer |  |
| `Faltas` | integer |  |
| `SalarioAnual` | decimal number |  |
| `DiasAnual` | integer |  |
| `PtuDias` | decimal number |  |
| `PtuSalarios` | decimal number |  |
| `ISR` | decimal number |  |
| `RutaXml` | string |  |
| `RutaPdf` | string |  |
| `UUID` | string |  |
| `FilePdf` | string |  |
| `FileXml` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaId": 1,
  "contratoId": 2,
  "contratoDesgloseId": 1,
  "formaPagoId": 3,
  "sdiId": 4,
  "diasCalculo": 1,
  "faltas": 1,
  "salarioAnual": 1.0,
  "diasAnual": 1,
  "ptuDias": 1.0,
  "ptuSalarios": 1.0,
  "isr": 1.0,
  "rutaXml": "sample string 5",
  "rutaPdf": "sample string 6",
  "uuid": "sample string 7",
  "filePdf": "sample string 8",
  "fileXml": "sample string 9"
}
```
</details>

<a id="modelo-nominaincidenciasmultiplescentroscostosescrituradto"></a>
### NominaIncidenciasMultiplesCentrosCostosEscrituraDto

Body de: [`PUT Nomina/Incidencias/{id}/MultipleCentroCosto`](#ep-put-nomina-incidencias-id-multiplecentrocosto)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaIncidenciaId` | integer | Required |
| `Fecha` | date | Required |
| `SucursalId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaIncidenciaId": 1,
  "fecha": "2026-12-15T16:03:48.0794419-08:00",
  "sucursalId": 1
}
```
</details>

<a id="modelo-nominaparametrosdto"></a>
### NominaParametrosDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `NominaId` | integer |  |
| `SalarioMinimo` | [TarifaSalarioMinimoDto](#modelo-tarifasalariominimodto) |  |
| `TarifaCoutaObreroPatronalAnio` | integer |  |
| `TarifasCoutaObreroPatronal` | Collection of [TarifaCoutaObreroPatronalDto](#modelo-tarifacoutaobreropatronaldto) |  |
| `TarifaIsrMensualAnio` | integer |  |
| `TarifasIsrMensual` | Collection of [TarifaIsrDto](#modelo-tarifaisrdto) |  |
| `TarifaSubsidioMensualAnio` | integer |  |
| `TarifasSubsidioMensual` | Collection of [TarifaSubsidioDto](#modelo-tarifasubsidiodto) |  |
| `TarifaIsrQuincenalAnio` | integer |  |
| `TarifasIsrQuincenal` | Collection of [TarifaIsrDto](#modelo-tarifaisrdto) |  |
| `TarifaSubsidioQuincenalAnio` | integer |  |
| `TarifasSubsidioQuincenal` | Collection of [TarifaSubsidioDto](#modelo-tarifasubsidiodto) |  |
| `TarifaIsrSemanalAnio` | integer |  |
| `TarifasIsrSemanal` | Collection of [TarifaIsrDto](#modelo-tarifaisrdto) |  |
| `TarifaSubsidioSemanalAnio` | integer |  |
| `TarifasSubsidioSemanal` | Collection of [TarifaSubsidioDto](#modelo-tarifasubsidiodto) |  |
| `TarifaFactorDeIntegracionAnio` | integer |  |
| `TarifaFactorDeIntegracion` | Collection of [TarifaFactorDeIntegracionDto](#modelo-tarifafactordeintegraciondto) |  |
| `Uma` | [TarifaUmaDto](#modelo-tarifaumadto) |  |
| `Umi` | [TarifaUmiDto](#modelo-tarifaumidto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaparametrosescrituradto"></a>
### NominaParametrosEscrituraDto

Body de: [`POST Nomina/Parametros`](#ep-post-nomina-parametros), [`PUT Nomina/Parametros/{id}`](#ep-put-nomina-parametros-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `NominaId` | integer | Required |
| `TarifaSalarioMinimoId` | integer | Required |
| `TarifaCuotaObreroPatronalAnio` | integer | Required |
| `TarifaIsrMensualAnio` | integer | Required |
| `TarifaSubsidioMensualAnio` | integer | Required |
| `TarifaIsrQuincenalAnio` | integer | Required |
| `TarifaSubsidioQuincenalAnio` | integer | Required |
| `TarifaIsrSemanalAnio` | integer | Required |
| `TarifaSubsidioSemanalAnio` | integer | Required |
| `TarifaFactorDeIntegracionAnio` | integer | Required |
| `TarifaUmaId` | integer | Required |
| `TarifaUmiId` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "nominaId": 1,
  "tarifaSalarioMinimoId": 2,
  "tarifaCuotaObreroPatronalAnio": 3,
  "tarifaIsrMensualAnio": 4,
  "tarifaSubsidioMensualAnio": 5,
  "tarifaIsrQuincenalAnio": 6,
  "tarifaSubsidioQuincenalAnio": 7,
  "tarifaIsrSemanalAnio": 8,
  "tarifaSubsidioSemanalAnio": 9,
  "tarifaFactorDeIntegracionAnio": 10,
  "tarifaUmaId": 11,
  "tarifaUmiId": 12
}
```
</details>

<a id="modelo-nominaptudto"></a>
### NominaPtuDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `FechaInicio` | date |  |
| `FechaFin` | date |  |
| `Periodicidad` | [PeriodicidadDto](#modelo-periodicidaddto) |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Descripcion` | string |  |
| `UtilidadFiscalDeclarada` | decimal number |  |
| `SalarioAnualTotal` | decimal number |  |
| `DiasAnualTotal` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominaptuescrituradto"></a>
### NominaPtuEscrituraDto

Body de: [`POST Nomina/Ptu`](#ep-post-nomina-ptu)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `FechaInicio` | date | Required |
| `FechaFin` | date | Required |
| `PeriodicidadId` | integer |  |
| `EmpresaId` | integer | Required |
| `Descripcion` | string |  |
| `UtilidadFiscalDeclarada` | decimal number | Required |
| `SalarioAnualTotal` | decimal number |  |
| `DiasAnualTotal` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "fechaInicio": "2026-12-15T16:02:13.8013367-08:00",
  "fechaFin": "2026-12-15T16:02:13.8013367-08:00",
  "periodicidadId": 1,
  "empresaId": 3,
  "descripcion": "sample string 4",
  "utilidadFiscalDeclarada": 5.0,
  "salarioAnualTotal": 1.0,
  "diasAnualTotal": 1
}
```
</details>

<a id="modelo-nominarecibodto"></a>
### NominaReciboDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `IncidenciaId` | integer |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Folio` | string |  |
| `UUID` | string |  |
| `RutaXML` | string |  |
| `RutaPDF` | string |  |
| `FileXml` | string |  |
| `FilePdf` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominareciboescrituradto"></a>
### NominaReciboEscrituraDto

Body de: [`POST Nomina/Recibo`](#ep-post-nomina-recibo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `IncidenciaId` | integer |  |
| `EmpresaId` | integer |  |
| `Folio` | string |  |
| `UUID` | string |  |
| `RutaXML` | string |  |
| `RutaPDF` | string |  |
| `PdfBase64` | string |  |
| `XmlBase64` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "incidenciaId": 1,
  "empresaId": 2,
  "folio": "sample string 3",
  "uuid": "sample string 4",
  "rutaXML": "sample string 5",
  "rutaPDF": "sample string 6",
  "pdfBase64": "sample string 7",
  "xmlBase64": "sample string 8"
}
```
</details>

<a id="modelo-nominasdidto"></a>
### NominaSdiDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Empleado` | [EmpleadoDto](#modelo-empleadodto) |  |
| `Monto` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-nominasdiescrituradto"></a>
### NominaSdiEscrituraDto

Body de: [`POST Nomina/Sdi`](#ep-post-nomina-sdi)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpleadoId` | integer | Required |
| `Sdi` | decimal number | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empleadoId": 1,
  "sdi": 2.0
}
```
</details>

<a id="modelo-nominatipomovimientoenum"></a>
### NominaTipoMovimientoEnum

| Nombre | Valor |
|---|---|
| `Deduccion` | `-1` |
| `None` | `0` |
| `Percepccion` | `1` |
| `CalculoAutomatico` | `2` |
| `CalculoExterno` | `3` |
| `OtroPago` | `4` |

<a id="modelo-paisdto"></a>
### PaisDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `FormatoCodigoPostal` | string |  |
| `FormatoDeRegistroIdentidadTributaria` | string |  |
| `ValidacionDeRegistroIdentidadTributaria` | string |  |
| `Agrupaciones` | string |  |

<a id="modelo-percepciondeduccionescrituradto"></a>
### PercepcionDeduccionEscrituraDto

Body de: [`POST PercepcionesDeducciones`](#ep-post-percepcionesdeducciones)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer | Required |
| `Clave` | string | Required |
| `Descripcion` | string | Required |
| `TipoMovimiento` | integer | Required |
| `TipoPercepcion` | integer | Required |
| `SatTipoPercepcionId` | integer |  |
| `SatTipoDeduccionId` | integer |  |
| `TipoOtroPagoId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "clave": "sample string 2",
  "descripcion": "sample string 3",
  "tipoMovimiento": 4,
  "tipoPercepcion": 5,
  "satTipoPercepcionId": 1,
  "satTipoDeduccionId": 1,
  "tipoOtroPagoId": 1
}
```
</details>

<a id="modelo-periodicidaddto"></a>
### PeriodicidadDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-persona"></a>
### Persona

| Propiedad | Tipo | Notas |
|---|---|---|
| `Sexo` | [SexoDto](#modelo-sexodto) |  |
| `Nombre` | string |  |
| `ApellidoPaterno` | string |  |
| `ApellidoMaterno` | string |  |
| `NombreCompleto` | string |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-peticionpaquetesatescrituradto"></a>
### PeticionPaqueteSatEscrituraDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `RfcSolicitante` | string |  |
| `fechaSolicitud` | string |  |
| `fechaInicial` | string |  |
| `fechaFinal` | string |  |
| `Status` | integer |  |
| `CodigoSolicitud` | string |  |
| `TipoCfdi` | integer |  |
| `RutaPaquete` | string |  |
| `UsuarioId` | integer |  |

<a id="modelo-peticionpaquetesatescriturafieldto"></a>
### PeticionPaqueteSatEscrituraFielDto

Body de: [`POST SolicitudCFDI/SolicitudValida`](#ep-post-solicitudcfdi-solicitudvalida), [`POST SolicitudCFDI/Solicitud`](#ep-post-solicitudcfdi-solicitud), [`POST SolicitudCFDI/Descarga`](#ep-post-solicitudcfdi-descarga)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Cer` | Collection of byte |  |
| `Key` | Collection of byte |  |
| `pass` | string |  |
| `ciec` | string |  |
| `Peticion` | [PeticionPaqueteSatEscrituraDto](#modelo-peticionpaquetesatescrituradto) |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "cer": "QEA=",
  "key": "QEA=",
  "pass": "sample string 1",
  "ciec": "sample string 2",
  "peticion": {
    "id": 1,
    "rfcSolicitante": "sample string 1",
    "fechaSolicitud": "sample string 2",
    "fechaInicial": "sample string 3",
    "fechaFinal": "sample string 4",
    "status": 5,
    "codigoSolicitud": "sample string 6",
    "tipoCfdi": 7,
    "rutaPaquete": "sample string 8",
    "usuarioId": 9
  }
}
```
</details>

<a id="modelo-profesiondto"></a>
### ProfesionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-proveedorescrituradto"></a>
### ProveedorEscrituraDto

Body de: [`POST Proveedores`](#ep-post-proveedores), [`PUT Proveedores/{id}`](#ep-put-proveedores-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `TipoProveedorId` | integer | Required |
| `Nombre` | string | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "tipoProveedorId": 1,
  "nombre": "sample string 2"
}
```
</details>

<a id="modelo-puestodto"></a>
### PuestoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Clave` | string |  |
| `Nombre` | string |  |
| `DescripcionActividades` | string |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-puestoescrituradto"></a>
### PuestoEscrituraDto

Body de: [`POST Puestos`](#ep-post-puestos), [`PUT Puestos/{id}`](#ep-put-puestos-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `Clave` | string | Required |
| `Nombre` | string | Required |
| `DescripcionActividades` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "clave": "sample string 2",
  "nombre": "sample string 3",
  "descripcionActividades": "sample string 4"
}
```
</details>

<a id="modelo-regimenempleadodto"></a>
### RegimenEmpleadoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-regimenfiscaldto"></a>
### RegimenFiscalDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Codigo` | string |  |
| `Descripcion` | string |  |
| `AplicaPersonaFisica` | boolean |  |
| `AplicaPersonaMoral` | boolean |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-registropatronaldto"></a>
### RegistroPatronalDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Clave` | string |  |
| `Riesgo` | decimal number |  |
| `SalarioMinimo` | decimal number |  |
| `AreaGeografica` | boolean |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Expedicion` | [DireccionDto](#modelo-direcciondto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-registropatronalescrituradto"></a>
### RegistroPatronalEscrituraDto

Body de: [`POST Empresas/RegistrosPatronales`](#ep-post-empresas-registrospatronales), [`PUT Empresas/{id}/RegistrosPatronales`](#ep-put-empresas-id-registrospatronales)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer | Required |
| `Clave` | string | Required |
| `Riesgo` | decimal number | Required |
| `SalarioMinimo` | decimal number | Required |
| `AreaGeografica` | boolean | Required |
| `CodigoPostalId` | integer | Required |
| `PaisId` | integer | Required |
| `EstadoId` | integer | Required |
| `MunicipioId` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "clave": "sample string 2",
  "riesgo": 3.0,
  "salarioMinimo": 4.0,
  "areaGeografica": true,
  "codigoPostalId": 6,
  "paisId": 7,
  "estadoId": 8,
  "municipioId": 9
}
```
</details>

<a id="modelo-relacionsataddcontrolescrituradto"></a>
### RelacionSatAddControlEscrituraDto

Body de: [`GET BuzonAddControl/RelacionSatAddControl/Archivo`](#ep-get-buzonaddcontrol-relacionsataddcontrol-archivo), [`POST BuzonAddControl/Guardar/RelacionSatAddControl/{rfc}`](#ep-post-buzonaddcontrol-guardar-relacionsataddcontrol-rfc)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `UUID` | string |  |
| `RutaDocumento` | string |  |
| `nombreArchivo` | string |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "uuid": "sample string 1",
  "rutaDocumento": "sample string 2",
  "nombreArchivo": "sample string 3"
}
```
</details>

<a id="modelo-retencionexternaempleadoescrituradto"></a>
### RetencionExternaEmpleadoEscrituraDto

Body de: [`POST Contratos/{id}/RetencionesExternasEmpleado`](#ep-post-contratos-id-retencionesexternasempleado)

| Propiedad | Tipo | Notas |
|---|---|---|
| `ContratoId` | integer |  |
| `TipoRetencionId` | integer |  |
| `PorcentajeFactorIntegracion` | decimal number |  |
| `Monto` | decimal number |  |
| `VSM` | decimal number |  |
| `RetencionVigente` | boolean |  |
| `NumeroCreditoInfonavit` | string |  |
| `FechaInicioDescuento` | date |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "contratoId": 1,
  "tipoRetencionId": 2,
  "porcentajeFactorIntegracion": 1.0,
  "monto": 1.0,
  "vsm": 1.0,
  "retencionVigente": true,
  "numeroCreditoInfonavit": "sample string 4",
  "fechaInicioDescuento": "2026-12-15T16:00:58.1759908-08:00"
}
```
</details>

<a id="modelo-rolescrituradto"></a>
### RolEscrituraDto

Body de: [`POST Roles`](#ep-post-roles), [`PUT Roles/{id}`](#ep-put-roles-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `Nombre` | string | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "nombre": "sample string 1"
}
```
</details>

<a id="modelo-rolpermisoescrituradto"></a>
### RolPermisoEscrituraDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `RolId` | integer | Required |
| `ModuloAccionId` | integer | Required |

<a id="modelo-sexodto"></a>
### SexoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-sucursaldto"></a>
### SucursalDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Nombre` | string |  |
| `Clave` | string |  |
| `Clasificacion` | [ClasificacionDto](#modelo-clasificaciondto) |  |
| `Direccion` | [DireccionDto](#modelo-direcciondto) |  |
| `Empresa` | [EmpresaDto](#modelo-empresadto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-sucursalescrituradto"></a>
### SucursalEscrituraDto

Body de: [`POST Sucursales`](#ep-post-sucursales), [`PUT Sucursales/{id}`](#ep-put-sucursales-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `EmpresaId` | integer |  |
| `Clave` | string | Required |
| `Nombre` | string | Required |
| `ClasificacionId` | integer |  |
| `CalleYnumero` | string |  |
| `CodigoPostalId` | integer |  |
| `EstadoId` | integer |  |
| `PaisId` | integer |  |
| `MunicipioId` | integer |  |
| `LocalidadId` | integer |  |
| `ColoniaId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "empresaId": 1,
  "clave": "sample string 1",
  "nombre": "sample string 2",
  "clasificacionId": 1,
  "calleYnumero": "sample string 3",
  "codigoPostalId": 4,
  "estadoId": 5,
  "paisId": 6,
  "municipioId": 7,
  "localidadId": 8,
  "coloniaId": 9
}
```
</details>

<a id="modelo-sueldodesglosedto"></a>
### SueldoDesgloseDto

Body de: [`POST Contratos/Desglose/Calcular/{idEmpleado}`](#ep-post-contratos-desglose-calcular-idempleado)

| Propiedad | Tipo | Notas |
|---|---|---|
| `SalarioDiarioIntegrado` | decimal number |  |
| `SueldoBase` | decimal number |  |
| `PensionAlimenticia` | decimal number |  |
| `CreditoInfonavit` | decimal number |  |
| `MercanciaCredito` | decimal number |  |
| `Isr` | decimal number |  |
| `Imss` | decimal number |  |
| `TotalPercepciones` | decimal number |  |
| `TotalDeducciones` | decimal number |  |
| `TotalNegoPagar` | decimal number |  |
| `SalarioDiario` | decimal number |  |
| `PremioAsistencia` | decimal number |  |
| `PremioPuntualidad` | decimal number |  |
| `BonoProductividad` | decimal number |  |
| `SalarioDiarioAdicional` | decimal number |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifacoutaobreropatronaldto"></a>
### TarifaCoutaObreroPatronalDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Codigo` | string |  |
| `Ramo` | string |  |
| `Prestacion` | string |  |
| `PorcentajePatron` | decimal number |  |
| `PorcentajeTrabajador` | decimal number |  |
| `Concepto` | string |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifafactordeintegraciondto"></a>
### TarifaFactorDeIntegracionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `AntiguedadInicio` | integer |  |
| `AntiguedadFin` | integer |  |
| `DiasDeVacaciones` | integer |  |
| `FactorDeVacaciones` | decimal number |  |
| `Aguinaldo` | integer |  |
| `FactorDeAguinaldo` | decimal number |  |
| `TotalFactor` | decimal number |  |
| `FactorDeIntegracion` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifafactordeintegracionescrituradto"></a>
### TarifaFactorDeIntegracionEscrituraDto

Body de: [`POST Tarifas/FactorIntegracion`](#ep-post-tarifas-factorintegracion)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `AntiguedadInicio` | integer | Required |
| `AntiguedadFin` | integer | Required |
| `DiasDeVacaciones` | integer | Required |
| `FactorDeVacaciones` | decimal number | Required |
| `Aguinaldo` | integer | Required |
| `FactorDeAguinaldo` | decimal number | Required |
| `TotalFactor` | decimal number | Required |
| `FactorDeIntegracion` | decimal number | Required |
| `Anio` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "antiguedadInicio": 1,
  "antiguedadFin": 2,
  "diasDeVacaciones": 3,
  "factorDeVacaciones": 4.0,
  "aguinaldo": 5,
  "factorDeAguinaldo": 6.0,
  "totalFactor": 7.0,
  "factorDeIntegracion": 8.0,
  "anio": 9
}
```
</details>

<a id="modelo-tarifafactorproporcionseptimodiadto"></a>
### TarifaFactorProporcionSeptimoDiaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Dias` | integer |  |
| `Factor` | decimal number |  |

<a id="modelo-tarifaisrdto"></a>
### TarifaIsrDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `LimiteInferior` | decimal number |  |
| `LimiteSuperior` | decimal number |  |
| `ExcedenteLimiteInferior` | decimal number |  |
| `PorcentajeExcedente` | decimal number |  |
| `ImpuestoMarginal` | decimal number |  |
| `CuotaFija` | decimal number |  |
| `ImpuestoDeterminado` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifaisrescrituradto"></a>
### TarifaIsrEscrituraDto

Body de: [`POST Tarifas/Isr/Anual`](#ep-post-tarifas-isr-anual), [`POST Tarifas/Isr/Mensual`](#ep-post-tarifas-isr-mensual), [`POST Tarifas/Isr/Quincenal`](#ep-post-tarifas-isr-quincenal), [`POST Tarifas/Isr/Semanal`](#ep-post-tarifas-isr-semanal)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `LimiteInferior` | decimal number |  |
| `LimiteSuperior` | decimal number |  |
| `PorcentajeExcedente` | decimal number |  |
| `CuotaFija` | decimal number |  |
| `Anio` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "limiteInferior": 1.0,
  "limiteSuperior": 2.0,
  "porcentajeExcedente": 3.0,
  "cuotaFija": 4.0,
  "anio": 5
}
```
</details>

<a id="modelo-tarifasalariominimodto"></a>
### TarifaSalarioMinimoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Monto` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifasalariominimoescrituradto"></a>
### TarifaSalarioMinimoEscrituraDto

Body de: [`POST Tarifas/SalarioMinimo`](#ep-post-tarifas-salariominimo)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `Monto` | decimal number | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "monto": 1.0
}
```
</details>

<a id="modelo-tarifasubsidiodto"></a>
### TarifaSubsidioDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Subsidio` | decimal number |  |
| `LimiteInferior` | decimal number |  |
| `LimiteSuperior` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifasubsidioescrituradto"></a>
### TarifaSubsidioEscrituraDto

Body de: [`POST Tarifas/Subsidio/Mensual`](#ep-post-tarifas-subsidio-mensual), [`POST Tarifas/Subsidio/Quincenal`](#ep-post-tarifas-subsidio-quincenal), [`POST Tarifas/Subsidio/Semanal`](#ep-post-tarifas-subsidio-semanal)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `LimiteInferior` | decimal number | Required |
| `LimiteSuperior` | decimal number | Required |
| `Subsidio` | decimal number | Required |
| `Anio` | integer | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "limiteInferior": 1.0,
  "limiteSuperior": 2.0,
  "subsidio": 3.0,
  "anio": 4
}
```
</details>

<a id="modelo-tarifaumadto"></a>
### TarifaUmaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Diario` | decimal number |  |
| `Mensual` | decimal number |  |
| `Anual` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifaumaescrituradto"></a>
### TarifaUmaEscrituraDto

Body de: [`POST Tarifas/Uma`](#ep-post-tarifas-uma)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `Anio` | integer | Required |
| `Diario` | decimal number | Required |
| `Mensual` | decimal number | Required |
| `Anual` | decimal number | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "anio": 1,
  "diario": 2.0,
  "mensual": 3.0,
  "anual": 4.0
}
```
</details>

<a id="modelo-tarifaumidto"></a>
### TarifaUmiDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Diario` | decimal number |  |
| `Mensual` | decimal number |  |
| `Anual` | decimal number |  |
| `Corporativo` | [CorporativoDto](#modelo-corporativodto) |  |
| `Anio` | integer |  |
| `Id` | integer |  |
| `Estatus` | [Estatus](#modelo-estatus) |  |
| `UsuarioCreo` | [Persona](#modelo-persona) |  |
| `FechaCreacion` | date |  |
| `UsuarioModifico` | [Persona](#modelo-persona) |  |
| `FechaModificacion` | date |  |

<a id="modelo-tarifaumiescrituradto"></a>
### TarifaUmiEscrituraDto

Body de: [`POST Tarifas/Umi`](#ep-post-tarifas-umi)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `Anio` | integer | Required |
| `Diario` | decimal number | Required |
| `Mensual` | decimal number | Required |
| `Anual` | decimal number | Required |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "anio": 1,
  "diario": 2.0,
  "mensual": 3.0,
  "anual": 4.0
}
```
</details>

<a id="modelo-tipoaplicacionbonodto"></a>
### TipoAplicacionBonoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Descripcion` | string |  |

<a id="modelo-tipoempleadodto"></a>
### TipoEmpleadoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-tipojornadadto"></a>
### TipoJornadaDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Clave` | string |  |
| `Nombre` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-tipopensiondto"></a>
### TipoPensionDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Clave` | string |  |
| `Nombre` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-tipopercepcionenum"></a>
### TipoPercepcionEnum

| Nombre | Valor |
|---|---|
| `Fija` | `1` |
| `Variable` | `2` |

<a id="modelo-tipopersonaenum"></a>
### TipoPersonaEnum

| Nombre | Valor |
|---|---|
| `Fisica` | `1` |
| `Moral` | `2` |

<a id="modelo-tiposangredto"></a>
### TipoSangreDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |
| `Codigo` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-tipotrabajadordto"></a>
### TipoTrabajadorDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Clave` | string |  |
| `Nombre` | string |  |
| `DescripcionCompleta` | string |  |

<a id="modelo-turnodto"></a>
### TurnoDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `Nombre` | string |  |

<a id="modelo-usuarioescrituradto"></a>
### UsuarioEscrituraDto

Body de: [`POST Usuarios`](#ep-post-usuarios), [`PUT Usuarios/{id}`](#ep-put-usuarios-id)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer | Required |
| `Nombre` | string | Required |
| `ApellidoPaterno` | string | Required |
| `ApellidoMaterno` | string | Required |
| `Email` | string | Required |
| `Pass` | string |  |
| `SexoId` | integer | Required |
| `FotoByte` | Collection of byte |  |
| `IsPassRequired` | boolean |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "nombre": "sample string 1",
  "apellidoPaterno": "sample string 2",
  "apellidoMaterno": "sample string 3",
  "email": "sample string 4",
  "pass": "sample string 5",
  "sexoId": 6,
  "fotoByte": "QEA=",
  "isPassRequired": false
}
```
</details>

<a id="modelo-usuariorolescrituradto"></a>
### UsuarioRolEscrituraDto

Body de: [`POST Usuarios/Rol`](#ep-post-usuarios-rol)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `UsuarioId` | integer |  |
| `RolId` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "usuarioId": 2,
  "rolId": 3
}
```
</details>

<a id="modelo-usuariosucursalescrituradto"></a>
### UsuarioSucursalEscrituraDto

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `UsuarioId` | integer |  |
| `SucursalId` | integer |  |

<a id="modelo-vacacionescrituradto"></a>
### VacacionEscrituraDto

Body de: [`POST Vacaciones`](#ep-post-vacaciones)

| Propiedad | Tipo | Notas |
|---|---|---|
| `Id` | integer |  |
| `CorporativoId` | integer |  |
| `AniosTrabajados` | integer |  |
| `Dias` | integer |  |
| `Anio` | integer |  |

<details><summary>Ejemplo JSON</summary>

```json
{
  "id": 1,
  "corporativoId": 1,
  "aniosTrabajados": 1,
  "dias": 2,
  "anio": 3
}
```
</details>

<a id="modelo-version"></a>
### Version

| Propiedad | Tipo | Notas |
|---|---|---|
| `Major` | integer |  |
| `Minor` | integer |  |
| `Build` | integer |  |
| `Revision` | integer |  |
| `MajorRevision` | integer |  |
| `MinorRevision` | integer |  |

<a id="observaciones"></a>
## 5. Observaciones y riesgos

Puntos a tomar en cuenta al consumir la API y a reportar al equipo del backend:

1. **Respuestas sin documentar.** Ningún endpoint publica la forma de su respuesta. Antes de escribir cada mapper, guardar una respuesta real como fixture de prueba.
2. **Un solo DTO para varias operaciones.** `AsistenciaEmpleadoEscrituraDto` sirve para registrar, foto, salida, descanso, comentario y editar hora. Qué campos lee cada uno lo decide el servidor; hay que confirmarlo con el backend o con la web.
3. **Credenciales en la URL.** `GET Empleados/Credenciales?Email=&Pass=`, `GET CustomHelp/CryptoPass?pass=` y `GET satgo/descargacdfi?Secret=` reciben datos sensibles en el query string, que queda en logs. La app no debe usarlos; para login se usa `POST Auth`.
4. **Help Page pública.** `/Help` expone el mapa completo de la API sin autenticación.
5. **Endpoints del reloj biométrico (`iclock/*`).** Siguen el protocolo de los relojes ZKTeco, que normalmente no lleva autenticación. Confirmar si están protegidos; no son para la app.
6. **Controladores duplicados o de prueba.** `Asistencia` parece la versión anterior de `AsistenciaEmpleado`; `NominaIncidenciaProyDemo` y `CertificadosPrueba` son de prueba. Usar `AsistenciaEmpleado`.
7. **Rutas ambiguas.** Algunas rutas chocan entre sí, por ejemplo `GET Modulos/Acciones/{id}` y `GET Modulos/Acciones/{tag}`, o `GET Nomina/Extraordinaria/{id}` y `GET Nomina/Extraordinaria/{fechaInicio}`. Hay que probar cuál responde.

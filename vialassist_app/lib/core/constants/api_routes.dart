class ApiRoutes {
  static const String authBase = '/auth';

  static const String checkAvailability = '$authBase/check-availability';
  static const String register = '$authBase/register';
  static const String verifyEmail = '$authBase/verify-email';
  static const String resendCode = '$authBase/resend-code';
  static const String login = '$authBase/login';
  static const String refresh = '$authBase/refresh';
  static const String me = '$authBase/me';
  static const String logout = '$authBase/logout';

  static const String vehiculos = '/vehiculos';
  static const String solicitudes = '/solicitudes';
  static const String metodosPago = '/metodos-pago';
  static const String tecnicos = '/tecnicos';
  static const String talleres = '/talleres';
  static const String notificaciones = '/notificaciones';

  // =========================
  // CLIENTE
  // =========================
  static const String misSolicitudes = '$solicitudes/mis-solicitudes';

  static String solicitudPorId(int id) => '$solicitudes/$id';

  static String actualizarEstadoSolicitud(int id) =>
      '$solicitudes/$id/estado';

  static String registrarPagoSolicitud(int id) =>
      '$solicitudes/$id/cobro/registrar-pago';

  static String seguimientoClienteSolicitud(int id) =>
      '$solicitudes/$id/seguimiento-cliente';

  // =========================
  // TÉCNICO
  // =========================
  static const String misAsignacionesTecnico =
      '$solicitudes/tecnico/mis-asignaciones';

  static String asignacionTecnicoPorSolicitud(int id) =>
      '$solicitudes/tecnico/mis-asignaciones/$id';

  static String actualizarEstadoAsignacionTecnico(int id) =>
      '$solicitudes/tecnico/mis-asignaciones/$id/estado';

  static const String miPerfilTecnico = '$tecnicos/me';
  static const String tecnicosDeMiTaller = '$tecnicos/mi-taller';
  static const String actualizarMiUbicacionTecnico = '$tecnicos/me/ubicacion';

  static String tecnicoPorId(int tecnicoId) => '$tecnicos/$tecnicoId';

  static String usuarioDeTecnico(int tecnicoId) =>
      '$tecnicos/$tecnicoId/usuario';

  static String tecnicosPorTaller(int tallerId) =>
      '$tecnicos/taller/$tallerId';

  static String actualizarTecnico(int tecnicoId) => '$tecnicos/$tecnicoId';

  static String actualizarDisponibilidadTecnico(int tecnicoId) =>
      '$tecnicos/$tecnicoId/disponibilidad';

  // =========================
  // TALLER
  // =========================
  static const String talleresActivos = '$talleres/activos';

  static const String solicitudesRecibidasTaller =
      '$solicitudes/taller/mis-recibidas';

  static const String solicitudesAsignadasTaller =
      '$solicitudes/taller/mis-asignadas';

  static String solicitudRecibidaTallerPorId(int id) =>
      '$solicitudes/taller/mis-recibidas/$id';

  static String aceptarSolicitudTaller(int id) =>
      '$solicitudes/taller/mis-recibidas/$id/aceptar';

  static String rechazarSolicitudTaller(int id) =>
      '$solicitudes/taller/mis-recibidas/$id/rechazar';

  static String asignarTecnico(int id) =>
      '$solicitudes/taller/mis-asignadas/$id/asignar-tecnico';

  static String actualizarAsignacionTecnicoTaller(int id) =>
      '$solicitudes/taller/mis-asignadas/$id/asignacion-tecnico';

  static String servicioPorSolicitud(int id) =>
      '$solicitudes/taller/mis-asignadas/$id/servicio';

  static String cobroPorSolicitud(int id) =>
      '$solicitudes/taller/mis-asignadas/$id/cobro';

  // =========================
  // VEHÍCULOS / PAGOS
  // =========================
  static const String tiposVehiculo = '$vehiculos/tipos/listar';
  static const String misVehiculos = '$vehiculos/mis-vehiculos';
  static const String metodosPagoDisponibles = '$metodosPago/disponibles';

  static String vehiculoPorId(int id) => '$vehiculos/$id';

  static String inactivarVehiculo(int id) => '$vehiculos/$id/inactivar';

  // =========================
  // NOTIFICACIONES
  // =========================
  static const String misNotificaciones =
      '$notificaciones/mis-notificaciones';

  static String notificacionesPorUsuario(int usuarioId) =>
      '$notificaciones/usuario/$usuarioId';

  static String marcarNotificacionLeida(int notificacionId) =>
      '$notificaciones/$notificacionId/leer';

  // =========================
// PAGOS / TRANSACCIONES
// =========================
static const String misTransaccionesCliente =
    '$metodosPago/mis-transacciones';

static const String miResumenPagosCliente =
    '$metodosPago/mi-resumen';

static const String misTransaccionesTaller =
    '$metodosPago/taller/mis-transacciones';

static const String miResumenPagosTaller =
    '$metodosPago/taller/mi-resumen';
}
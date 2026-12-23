// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'adair_flutter_lib_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AdairFlutterLibLocalizationsEs extends AdairFlutterLibLocalizations {
  AdairFlutterLibLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get add => 'Agregar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get ok => 'Está bien';

  @override
  String get error => 'Error';

  @override
  String get warning => 'Advertencia';

  @override
  String get continueString => 'Continuar';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String yearsFormat(int numOfYears) {
    return '${numOfYears}a';
  }

  @override
  String daysFormat(int numOfDays) {
    return '${numOfDays}d';
  }

  @override
  String hoursFormat(int numOfHours) {
    return '${numOfHours}h';
  }

  @override
  String minutesFormat(int numOfMinutes) {
    return '${numOfMinutes}min';
  }

  @override
  String secondsFormat(int numOfSeconds) {
    return '${numOfSeconds}s';
  }

  @override
  String dateTimeFormat(String date, String time) {
    return '$date a las $time';
  }

  @override
  String dateRangeFormat(String from, String to) {
    return '$from a $to';
  }

  @override
  String monthDayOrdinalFormat(String month, String day) {
    return '$day de $month';
  }

  @override
  String dateWithYearFormat(String date, String year) {
    return '$date de $year';
  }

  @override
  String dateTimeRangeSameDayFormat(
    String date,
    String startTime,
    String endTime,
  ) {
    return '$date, de $startTime a $endTime';
  }

  @override
  String get now => 'Now';

  @override
  String get durationAllDates => 'Todas las fechas';

  @override
  String get durationToday => 'Hoy';

  @override
  String get durationYesterday => 'Ayer';

  @override
  String get durationThisWeek => 'Esta semana';

  @override
  String get durationThisMonth => 'Este mes';

  @override
  String get durationThisYear => 'Este año';

  @override
  String get durationLastWeek => 'Última semana';

  @override
  String get durationLastMonth => 'Último mes';

  @override
  String get durationLastYear => 'Último año';

  @override
  String get durationLast7Days => 'Últimos 7 días';

  @override
  String get durationLast14Days => 'Últimos 14 días';

  @override
  String get durationLast30Days => 'Últimos 30 días';

  @override
  String get durationLast60Days => 'Últimos 60 días';

  @override
  String get durationLast12Months => 'Últimos 12 meses';

  @override
  String get durationCustom => 'Personalizado';

  @override
  String proPageUpgradeTitle(String appName) {
    return 'Actualiza a $appName';
  }

  @override
  String get proPageProTitle => 'Pro';

  @override
  String proPageYearlyTitle(String price) {
    return '$price / año';
  }

  @override
  String proPageYearlyTrial(int numOfDays) {
    return '+$numOfDays días gratis';
  }

  @override
  String get proPageYearlySubtext => 'Facturado anualmente';

  @override
  String proPageMonthlyTitle(String price) {
    return '$price al mes';
  }

  @override
  String proPageMonthlyTrial(int numOfDays) {
    return '+$numOfDays días gratis';
  }

  @override
  String get proPageMonthlySubtext => 'Facturado mensualmente';

  @override
  String get proPageFetchError =>
      'No se pueden obtener las opciones de suscripción. Asegúrate de que tu dispositivo esté conectado a Internet y vuelve a intentarlo.';

  @override
  String get proPageUpgradeSuccess => '¡Felicidades, eres un usuario Pro!';

  @override
  String get proPageRestoreQuestion => '¿Compraste Pro en otro dispositivo?';

  @override
  String get proPageRestoreAction => 'Restaurar.';

  @override
  String get proPageRestoreNoneFoundAppStore =>
      'No se encontraron compras anteriores. Asegúrate de haber iniciado sesión con el mismo ID de Apple con el que realizaste la compra original.';

  @override
  String get proPageRestoreNoneFoundGooglePlay =>
      'No se encontraron compras anteriores. Asegúrate de haber iniciado sesión con la misma cuenta de Google con la que realizaste la compra original.';

  @override
  String get proPageRestoreError =>
      'Ocurrió un error inesperado. Asegúrate de que tu dispositivo esté conectado a Internet y vuelve a intentarlo.';

  @override
  String get proPageDisclosureApple =>
      'Cancela en cualquier momento. La facturación comienza después de que finalice el período de prueba gratuito. El período de prueba gratuito solo es válido para nuevos suscriptores. Las suscripciones se renuevan automáticamente a menos que se cancelen al menos 24 horas antes del final del período de suscripción actual. Todas las suscripciones se pueden gestionar a través de la App Store. Cualquier parte no utilizada del período de prueba gratuito se perderá cuando se compre una suscripción.';

  @override
  String get proPageDisclosureAndroid =>
      'Cancela en cualquier momento. La facturación comienza después de que finalice el período de prueba gratuito. El período de prueba gratuito es válido solo para nuevos suscriptores. Las suscripciones se renuevan automáticamente a menos que se cancelen al menos 24 horas antes del final del período de suscripción actual. Todas las suscripciones se pueden gestionar a través de Google Play Store. Cualquier parte no utilizada del período de prueba gratuito se perderá cuando se compre una suscripción.';

  @override
  String get dateFormatMonth => 'MMM';

  @override
  String get dateFormatMonthDay => 'd \'de\' MMM';

  @override
  String get dateFormatMonthDayYear => 'd \'de\' MMM \'de\' yyyy';

  @override
  String get dateFormatMonthDayYearFull => 'd \'de\' MMMM \'de\' yyyy';

  @override
  String get dateFormatMonthFull => 'MMMM';

  @override
  String get dateFormatMonthYearFull => 'MMMM \'de\' yyyy';

  @override
  String get dateFormatWeekDay => 'E';

  @override
  String get dateFormatWeekDayFull => 'EEEE';

  @override
  String get no => 'No';

  @override
  String get yes => 'Sí';

  @override
  String get proChipButtonLabel => 'Pro';

  @override
  String get notificationPermissionPageTitle => 'Notificar';

  @override
  String get setPermissionButton => 'Establecer permiso';

  @override
  String get signInPageEmailLabel => 'Correo electrónico';

  @override
  String get signInPagePasswordLabel => 'Contraseña';

  @override
  String get signInPageSignInButton => 'Iniciar sesión';

  @override
  String landingPageInitError(Object appName) {
    return '¡Oh no! Algo salió mal durante la inicialización. El equipo de $appName ha sido notificado y nos disculpamos por las molestias.';
  }

  @override
  String get by => 'por';

  @override
  String get signInPageErrorInvalidEmail =>
      'El formato de la dirección de correo electrónico no es válido.';

  @override
  String get signInPageErrorNetworkFailed =>
      'Comprueba tu conexión a Internet y vuelve a intentarlo.';

  @override
  String get signInPageErrorOperationNotAllowed =>
      'El inicio de sesión con correo electrónico y contraseña está deshabilitado para esta aplicación.';

  @override
  String get signInPageErrorTokenExpired =>
      'La autenticación ha expirado. Inténtalo de nuevo.';

  @override
  String get signInPageErrorTooManyRequests =>
      'Se han realizado demasiados intentos de inicio de sesión. Inténtalo de nuevo más tarde.';

  @override
  String get signInPageErrorUserDisabled =>
      'La cuenta de usuario ha sido deshabilitada.';

  @override
  String get signInPageErrorUserNotFound =>
      'No existe ningún usuario con la dirección de correo electrónico proporcionada.';

  @override
  String get signInPageErrorInvalidCredentials =>
      'El correo electrónico o la contraseña son incorrectos.';

  @override
  String get signInPageErrorGeneric =>
      'Se produjo un error al iniciar sesión. Inténtalo de nuevo.';

  @override
  String get inputNameLabel => 'Nombre';

  @override
  String get inputDescriptionLabel => 'Descripción';

  @override
  String get inputEmailLabel => 'Correo electrónico';

  @override
  String get inputGenericRequired => 'Requerido';

  @override
  String get inputInvalidNumber => 'Entrada de número inválida';

  @override
  String get inputInvalidEmail => 'Formato de correo electrónico inválido';

  @override
  String inputUnknownError(Object code) {
    return 'Error desconocido ($code).';
  }

  @override
  String inputErrorWithDetails(Object details) {
    return '$details';
  }

  @override
  String get emailRateLimitedTitle => 'Por favor, espera';

  @override
  String get emailRateLimitedMessage =>
      'Nos enviaste un mensaje recientemente. Por favor, espera unos minutos antes de enviar otro.';

  @override
  String get signInPageResetPasswordButton => '¿Olvidaste tu contraseña?';

  @override
  String get signInPageResetPasswordDialogTitle => 'Restablecer contraseña';

  @override
  String get signInPageResetPasswordDialogMessage =>
      'Ingresa tu dirección de correo electrónico y te enviaremos instrucciones para restablecer tu contraseña.';

  @override
  String get signInPageResetPasswordDialogAction => 'Restablecer contraseña';

  @override
  String get signInPageResetPasswordConfirmation =>
      'Se han enviado las instrucciones para restablecer tu contraseña a tu correo electrónico. Asegúrate de revisar tu carpeta de correo no deseado.';

  @override
  String get signInPageResetPasswordUnavailableError =>
      'No pudimos enviar el correo para restablecer tu contraseña. Inténtalo de nuevo más tarde.';

  @override
  String get version => 'Versión';

  @override
  String get feedbackPageTitle => 'Enviar comentarios';

  @override
  String get feedbackPageMessage => 'Mensaje';

  @override
  String get feedbackPageBugType => 'Bicho';

  @override
  String get feedbackPageSuggestionType => 'Sugerencia';

  @override
  String get feedbackPageFeedbackType => 'Retroalimentación';

  @override
  String get feedbackPageSendData => 'Enviar datos';

  @override
  String get feedbackPageSendDataDescription =>
      'Los datos de la aplicación, excluyendo fotos, se enviarán para ayudar en nuestra investigación.';

  @override
  String get feedbackPageSentTitle => 'Enviado';

  @override
  String get feedbackPageSentMessage =>
      'Mensaje enviado. Por favor, espera de 1 a 2 días hábiles para recibir una respuesta.';

  @override
  String get feedbackPageConnectionError =>
      'Sin conexión a internet. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String feedbackPageErrorSending(String email) {
    return 'Error al enviar comentarios. Por favor, inténtalo de nuevo más tarde o envía un correo a $email directamente.';
  }

  @override
  String rateApp(String appName) {
    return 'Califica $appName';
  }

  @override
  String get rateAppError =>
      'No se puede abrir la tienda de aplicaciones. Asegúrate de que esté instalada y habilitada.';
}

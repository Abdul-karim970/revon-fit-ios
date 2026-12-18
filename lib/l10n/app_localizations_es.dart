// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get open => 'Abrir';

  @override
  String get all => 'Todo';

  @override
  String get clear => 'Borrar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get remove => 'Quitar';

  @override
  String get more => 'Más opciones';

  @override
  String get optional => 'Opcional';

  @override
  String get required => 'Completa este campo.';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get finish => 'Terminar';

  @override
  String get skip => 'Omitir';

  @override
  String get leave => 'Salir';

  @override
  String get send => 'Enviar';

  @override
  String get share => 'Compartir';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get search => 'Buscar';

  @override
  String get today => 'Hoy';

  @override
  String get time => 'Tiempo';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get noData => 'Aún no hay datos';

  @override
  String get justNow => 'Ahora mismo';

  @override
  String minutesAgo(int n) {
    return 'Hace $n min';
  }

  @override
  String hoursAgo(int n) {
    return 'Hace $n h';
  }

  @override
  String get errorOffline => 'Sin conexión a internet. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorTimeout => 'Esto está tardando demasiado. Inténtalo de nuevo.';

  @override
  String get errorBlocked => 'El servidor no respondió como se esperaba. Inténtalo de nuevo en un minuto.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get cannotOpenLink => 'Ninguna aplicación de este teléfono puede abrir esto.';

  @override
  String get cannotUndo => 'Esta acción no se puede deshacer.';

  @override
  String get firebaseMissingTitle => 'Firebase aún no está configurado';

  @override
  String get firebaseMissingText =>
      'Ejecuta «flutterfire configure» en la carpeta del proyecto y vuelve a iniciar la aplicación. Los pasos están en README.md.';

  @override
  String get welcomeText => 'Entrenamientos, comidas y un entrenador que conoce tu objetivo.';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get continueWithEmail => 'Continuar con correo electrónico';

  @override
  String get haveAccount => 'Ya tengo una cuenta';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logoutAsk => '¿Cerrar sesión en tu cuenta?';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get passwordHint => 'Al menos 8 caracteres';

  @override
  String get passwordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get enterEmailFirst => 'Escribe primero tu correo electrónico.';

  @override
  String get resetSent => 'Si este correo tiene una cuenta, recibirás un enlace para crear una contraseña nueva.';

  @override
  String get authWrongPassword => 'El correo electrónico o la contraseña no son correctos.';

  @override
  String get authEmailInUse => 'Este correo electrónico ya tiene una cuenta. Inicia sesión.';

  @override
  String get authWeakPassword => 'Esta contraseña es demasiado fácil de adivinar. Elige una más larga.';

  @override
  String get authBadEmail => 'Escribe un correo electrónico válido.';

  @override
  String get authTooMany => 'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get authOtherMethod => 'Este correo inicia sesión de otra forma. Usa el método que elegiste la primera vez.';

  @override
  String get authFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get verifyEmailTitle => 'Confirma tu correo electrónico';

  @override
  String verifyEmailText(String email) {
    return 'Enviamos un enlace a $email. Ábrelo y vuelve aquí.';
  }

  @override
  String get iVerified => 'Ya lo confirmé';

  @override
  String get sendAgain => 'Enviar de nuevo';

  @override
  String get emailSent => 'Correo enviado.';

  @override
  String get emailVerified => 'Tu correo electrónico está confirmado.';

  @override
  String get notVerifiedYet => 'Aún no está confirmado. Abre primero el enlace del correo.';

  @override
  String stepOf(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get aboutYou => 'Sobre ti';

  @override
  String get yourBody => 'Tu cuerpo';

  @override
  String get yourGoal => '¿Cuál es tu objetivo?';

  @override
  String get yourTraining => 'Tu entrenamiento';

  @override
  String get gender => 'Género';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get chooseDate => 'Elige una fecha';

  @override
  String get height => 'Estatura';

  @override
  String get weight => 'Peso';

  @override
  String get age => 'Edad';

  @override
  String get currentWeight => 'Peso actual';

  @override
  String get targetWeight => 'Peso objetivo';

  @override
  String get fitnessGoal => 'Objetivo';

  @override
  String get activityLevel => 'Nivel de actividad';

  @override
  String get workoutExperience => 'Experiencia de entrenamiento';

  @override
  String get workoutDays => 'Días preferidos para entrenar';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabDiet => 'Dieta';

  @override
  String get tabShop => 'Tienda';

  @override
  String get tabCommunity => 'Comunidad';

  @override
  String get tabSchedule => 'Calendario';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get goodMorning => 'Buenos días';

  @override
  String get goodAfternoon => 'Buenas tardes';

  @override
  String get goodEvening => 'Buenas noches';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get noNotifications => 'Aún no hay notificaciones';

  @override
  String get markAllRead => 'Marcar todo como leído';

  @override
  String get unread => 'Sin leer';

  @override
  String get dailyProgress => 'Progreso del seguimiento diario';

  @override
  String get stepsCount => 'Recuento de pasos';

  @override
  String get waterIntake => 'Consumo de agua';

  @override
  String ofTarget(String target) {
    return 'de $target';
  }

  @override
  String ml(String amount) {
    return '$amount ml';
  }

  @override
  String get addGlass => 'Añadir un vaso de 250 ml';

  @override
  String get removeGlass => 'Quitar un vaso de 250 ml';

  @override
  String get connect => 'Conectar';

  @override
  String get fromYourPhone => 'Desde tu teléfono';

  @override
  String get noStepsYet => 'Sin pasos registrados hoy';

  @override
  String get stepsUnsupported => 'Este teléfono no comparte los pasos';

  @override
  String get stepsNotAllowed => 'Los pasos quedarán vacíos hasta que permitas el acceso a tus datos de pasos.';

  @override
  String get assignedWorkout => 'Entrenamiento asignado';

  @override
  String get assignedDiet => 'Dieta asignada';

  @override
  String get noAssignedWorkout => 'Ahora no tienes ningún entrenamiento asignado.';

  @override
  String get noAssignedDiet => 'Ahora no tienes ninguna dieta asignada.';

  @override
  String get bodyParts => 'Ejercicios por grupo muscular';

  @override
  String get byEquipment => 'Ejercicios por equipamiento';

  @override
  String get workouts => 'Entrenamientos';

  @override
  String get exercises => 'Ejercicios';

  @override
  String get diets => 'Dietas';

  @override
  String get searchHint => 'Ejercicios, entrenamientos, dietas';

  @override
  String get searchStart => 'Escribe al menos dos letras';

  @override
  String get nothingFound => 'No se encontró nada';

  @override
  String get searchExercises => 'Buscar ejercicios';

  @override
  String get searchWorkouts => 'Buscar entrenamientos';

  @override
  String get searchDiets => 'Buscar dietas';

  @override
  String get searchProducts => 'Buscar productos';

  @override
  String get noExercises => 'No se encontraron ejercicios';

  @override
  String get noWorkouts => 'No se encontraron entrenamientos';

  @override
  String get noDiets => 'No se encontraron dietas';

  @override
  String get noProducts => 'No se encontraron productos';

  @override
  String get instructions => 'Instrucciones';

  @override
  String get watchVideo => 'Ver vídeo';

  @override
  String get videoFailed => 'El vídeo no se cargó. Reintentar';

  @override
  String get askAboutExercise => 'Preguntar al asistente';

  @override
  String get logExercise => 'Registrar este ejercicio';

  @override
  String get exerciseSaved => 'Guardado en tu historial de ejercicios.';

  @override
  String get whatDidYouDo => '¿Qué hiciste?';

  @override
  String get sets => 'Series';

  @override
  String get reps => 'Repeticiones';

  @override
  String setsReps(int sets, String reps) {
    return '$sets × $reps';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n series', one: '1 serie');
    return '$_temp0';
  }

  @override
  String repsCount(String reps) {
    return '$reps repeticiones';
  }

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String restFor(int n) {
    return '$n s de descanso';
  }

  @override
  String kcal(String amount) {
    return '$amount kcal';
  }

  @override
  String kcalPerDay(String amount) {
    return '$amount kcal al día';
  }

  @override
  String daysPerWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n días por semana', one: '1 día por semana');
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n días', one: '1 día');
    return '$_temp0';
  }

  @override
  String dayNumber(int n) {
    return 'Día $n';
  }

  @override
  String get addFavorite => 'Añadir a favoritos';

  @override
  String get removeFavorite => 'Quitar de favoritos';

  @override
  String get startWorkout => 'Empezar entrenamiento';

  @override
  String get finishWorkout => 'Terminar entrenamiento';

  @override
  String get workoutDone => '¡Bien hecho! Tu entrenamiento está guardado.';

  @override
  String get finishEarly => '¿Terminar ahora?';

  @override
  String finishEarlyText(int done, int total) {
    return 'Completaste $done de $total ejercicios. Solo se guardarán esos.';
  }

  @override
  String get leaveWorkout => '¿Salir de este entrenamiento?';

  @override
  String get leaveWorkoutText => 'Lo que has hecho hasta ahora no se guardará.';

  @override
  String get rest => 'Descanso';

  @override
  String get completed => 'Completado';

  @override
  String get notCompleted => 'Sin completar';

  @override
  String get markCompleted => 'Marcar como completado';

  @override
  String get featured => 'Destacadas';

  @override
  String get meals => 'Comidas';

  @override
  String get noMeals => 'Esta dieta aún no tiene comidas.';

  @override
  String get markEaten => 'Marcar comida como completada';

  @override
  String get markNotEaten => 'Marcar comida como no completada';

  @override
  String get totalPerDay => 'Total por día';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasas';

  @override
  String mealTotals(String kcal, String protein, String carbs, String fat) {
    return '$kcal kcal · $protein g de proteína · $carbs g de carbohidratos · $fat g de grasa';
  }

  @override
  String get inStock => 'Disponible';

  @override
  String get outOfStock => 'No disponible';

  @override
  String get newPost => 'Nueva publicación';

  @override
  String get post => 'Publicación';

  @override
  String get postHint => 'Comparte tu progreso o haz una pregunta';

  @override
  String get publish => 'Publicar';

  @override
  String get noPosts => 'Aún no hay publicaciones';

  @override
  String get noPostsText => 'Sé la primera persona en compartir algo.';

  @override
  String get like => 'Me gusta';

  @override
  String get unlike => 'Quitar me gusta';

  @override
  String get bookmark => 'Guardar publicación';

  @override
  String get removeBookmark => 'Quitar de guardados';

  @override
  String get comments => 'Comentarios';

  @override
  String get noComments => 'Aún no hay comentarios.';

  @override
  String get writeComment => 'Escribe un comentario';

  @override
  String get deletePost => '¿Eliminar esta publicación?';

  @override
  String get deleteComment => '¿Eliminar este comentario?';

  @override
  String get report => 'Denunciar';

  @override
  String get reportWhy => '¿Qué problema tiene?';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String blockPerson(String name) {
    return 'Bloquear a $name';
  }

  @override
  String get blockText => 'Ya no verán las publicaciones ni los comentarios del otro. Puedes deshacerlo en Configuración.';

  @override
  String get blockedPeople => 'Personas bloqueadas';

  @override
  String get nobodyBlocked => 'No has bloqueado a nadie';

  @override
  String get postBookmarks => 'Publicaciones guardadas';

  @override
  String get noBookmarks => 'Aún no hay publicaciones guardadas';

  @override
  String get addToCalendar => 'Añadir al calendario';

  @override
  String get removeFromCalendar => '¿Quitar esto de tu calendario?';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get nothingPlanned => 'No hay nada planificado para este día.';

  @override
  String plannedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n planificados', one: '1 planificado', zero: 'Nada planificado');
    return '$_temp0';
  }

  @override
  String get byCoach => 'Planificado por tu entrenador';

  @override
  String get workoutPlan => 'Plan de entrenamiento';

  @override
  String get otherActivity => 'Otra actividad';

  @override
  String get activityName => 'Actividad';

  @override
  String get activityHint => 'Por ejemplo: caminata por la tarde';

  @override
  String get addTime => 'Añadir una hora';

  @override
  String get reminder => 'Recordatorio';

  @override
  String get noReminder => 'Sin recordatorio';

  @override
  String get atStart => 'A la hora de inicio';

  @override
  String minutesBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutos antes', one: '1 minuto antes');
    return '$_temp0';
  }

  @override
  String get notes => 'Notas';

  @override
  String get workoutHistory => 'Historial de entrenamientos';

  @override
  String get exerciseHistory => 'Historial de ejercicios';

  @override
  String get noHistory => 'Aún no hay nada aquí';

  @override
  String get noHistoryText => 'Aquí aparecerá lo que completes.';

  @override
  String get aiAssistant => 'Asistente de fitness con IA';

  @override
  String get aiOff => 'El asistente no está disponible en este momento.';

  @override
  String get aiDisclaimer => 'El asistente puede equivocarse y no sustituye a un médico.';

  @override
  String get askAnything => 'Pregunta sobre entrenamiento o comida';

  @override
  String get thinking => 'Pensando…';

  @override
  String get conversations => 'Conversaciones';

  @override
  String get newConversation => 'Nueva conversación';

  @override
  String get noConversations => 'Aún no hay conversaciones';

  @override
  String askExplain(String name) {
    return 'Explícame «$name»';
  }

  @override
  String get askToday => '¿Qué entrenamiento hago hoy?';

  @override
  String get askEat => '¿Qué puedo comer después de entrenar?';

  @override
  String get askMuscle => '¿Cómo gano masa muscular?';

  @override
  String get askProgress => '¿Cómo va mi progreso esta semana?';

  @override
  String messagesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hoy te quedan $n mensajes.',
      one: 'Hoy te queda 1 mensaje.',
      zero: 'Hoy no te quedan mensajes.',
    );
    return '$_temp0';
  }

  @override
  String get metrics => 'Métricas';

  @override
  String get recordWeight => 'Registrar peso';

  @override
  String now(String value) {
    return 'Ahora $value';
  }

  @override
  String target(String value) {
    return 'Objetivo $value';
  }

  @override
  String change(String value) {
    return 'Cambio $value';
  }

  @override
  String get workoutsCompleted => 'Entrenamientos completados';

  @override
  String workoutCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entrenamientos', one: '1 entrenamiento');
    return '$_temp0';
  }

  @override
  String planCompletion(int percent) {
    return '$percent % de tu plan';
  }

  @override
  String get steps => 'Pasos';

  @override
  String stepCount(String n) {
    return '$n pasos';
  }

  @override
  String get stepsAverage => 'Pasos, media diaria por semana';

  @override
  String get waterAverage => 'Agua, media diaria por semana';

  @override
  String get assignedWorkoutDiet => 'Entrenamiento y dieta asignados';

  @override
  String get favorites => 'Entrenamientos y nutrición favoritos';

  @override
  String get noFavorites => 'Aún no hay favoritos';

  @override
  String get noFavoritesText => 'Toca el corazón en un entrenamiento o una dieta para guardarlo aquí.';

  @override
  String get dailyReminders => 'Recordatorios diarios';

  @override
  String get newReminder => 'Nuevo recordatorio';

  @override
  String get noReminders => 'Aún no hay recordatorios';

  @override
  String get noRemindersText => 'Añade uno para el agua, las comidas, los entrenamientos o tu peso.';

  @override
  String get reminderText => 'Texto del recordatorio';

  @override
  String get repeatOn => 'Repetir los días';

  @override
  String get everyDay => 'Todos los días';

  @override
  String get deleteReminder => '¿Eliminar este recordatorio?';

  @override
  String get blogs => 'Blogs';

  @override
  String get noBlogs => 'Aún no hay artículos';

  @override
  String get settings => 'Configuración';

  @override
  String get language => 'Idioma';

  @override
  String get privacyTitle => 'Privacidad y cuenta';

  @override
  String get deleteMyAccount => 'Eliminar mi cuenta';

  @override
  String get deleteAccountAsk => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountText =>
      'Solicita la eliminación de tu cuenta y los datos asociados. Si falla algún paso, vuelve a iniciar sesión para reintentarlo. Algunos registros pueden conservarse si es obligatorio; la eliminación solo se completa cuando el servicio la confirma.';

  @override
  String get confirmWithPassword => 'Escribe tu contraseña para confirmar';

  @override
  String get accountDeleted =>
      'Se eliminaron tu perfil y tu acceso. La eliminación completa de los datos aún requiere confirmación del servicio.';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get choosePhoto => 'Elegir de la galería';

  @override
  String get takePhoto => 'Tomar una foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get aboutApp => 'Acerca de la aplicación';

  @override
  String get aboutDefault => 'Revon Fit AI te ayuda a entrenar, comer bien y seguir tu progreso.';

  @override
  String get terms => 'Términos de uso';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get contactSupport => 'Contactar con soporte';

  @override
  String get licenses => 'Licencias de código abierto';
}

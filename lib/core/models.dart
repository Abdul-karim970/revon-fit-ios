import 'api.dart';

// Typed views on the API's JSON. They cost nothing at run time and keep field names in one place.

double? _double(Object? v) => (v as num?)?.toDouble();
DateTime _moment(Object? v) => DateTime.parse(v as String).toLocal();
DateTime _day(Object? v) => DateTime.parse(v as String);
List<T> _list<T>(Object? v, T Function(Json) make) => [for (final e in (v as List? ?? const [])) make(e as Json)];

/// A choice with a stored value and a label in the user's language.
extension type Option(Json j) {
  Object get value => j['value'] as Object;
  String get label => j['label'] as String;
}

extension type Category(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String? get description => j['description'] as String?;
  String? get imageUrl => j['image_url'] as String?;
}

extension type Profile(Json j) {
  Option? get gender => j['gender'] == null ? null : Option(j['gender'] as Json);
  DateTime? get birthDate => j['date_of_birth'] == null ? null : _day(j['date_of_birth']);
  int? get age => j['age'] as int?;
  double? get heightCm => _double(j['height_cm']);
  double? get weightKg => _double(j['weight_kg']);
  double? get targetKg => _double(j['target_weight_kg']);
  Category? get goal => j['goal'] == null ? null : Category(j['goal'] as Json);
  Option? get activity => j['activity_level'] == null ? null : Option(j['activity_level'] as Json);
  Option? get experience => j['workout_experience'] == null ? null : Option(j['workout_experience'] as Json);
  List<int> get days => (j['preferred_workout_days'] as List).cast<int>();
}

extension type AppUser(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String? get email => j['email'] as String?;
  bool get emailVerified => j['email_verified'] as bool;
  String? get photoUrl => j['photo_url'] as String?;
  String get locale => j['locale'] as String;
  bool get onboarded => j['onboarding_completed'] as bool;
  Profile get profile => Profile(j['profile'] as Json);
}

extension type AppConfig(Json j) {
  String get appName => j['app_name'] as String;
  bool get aiEnabled => j['ai_enabled'] as bool;
  String? get logoUrl => j['logo_url'] as String?;
  String? get supportEmail => j['support_email'] as String?;
  String? get about => j['about'] as String?;
  String? get terms => j['terms'] as String?;
  String? get privacy => j['privacy'] as String?;
  List<Option> options(String name) => _list((j['options'] as Json)[name], Option.new);
}

extension type Exercise(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String get description => j['description'] as String;
  String get instructions => j['instructions'] as String;
  String? get imageUrl => j['image_url'] as String?;
  String? get videoUrl => j['video_url'] as String?;
  Category get category => Category(j['category'] as Json);
  Category get equipment => Category(j['equipment'] as Json);
  Option get difficulty => Option(j['difficulty'] as Json);
  int? get calories => j['calories_estimate'] as int?;
  int? get sets => j['default_sets'] as int?;
  String? get reps => j['default_reps'] as String?;
}

extension type PlanItem(Json j) {
  int? get sets => j['sets'] as int?;
  String? get reps => j['reps'] as String?;
  int? get seconds => j['duration_seconds'] as int?;
  int get rest => j['rest_seconds'] as int;
  Exercise get exercise => Exercise(j['exercise'] as Json);
}

extension type PlanDay(Json j) {
  int get number => j['day_number'] as int;
  List<PlanItem> get items => _list(j['exercises'], PlanItem.new);
}

extension type Workout(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String get description => j['description'] as String;
  String? get imageUrl => j['image_url'] as String?;
  Category get goal => Category(j['goal'] as Json);
  Option get difficulty => Option(j['difficulty'] as Json);
  int get minutes => j['duration_minutes'] as int;
  int get daysPerWeek => j['days_per_week'] as int;
  int get exerciseCount => j['exercises_count'] as int? ?? 0;
  bool get isFavorite => j['is_favorite'] as bool? ?? false;
  List<PlanDay> get days => _list(j['days'], PlanDay.new);
}

extension type Nutrition(Json j) {
  double get calories => _double(j['calories'])!;
  double get protein => _double(j['protein_g'])!;
  double get carbs => _double(j['carbs_g'])!;
  double get fat => _double(j['fat_g'])!;
}

extension type Food(Json j) {
  String get name => j['name'] as String;
  String get serving => j['serving'] as String;
  String? get imageUrl => j['image_url'] as String?;
  Nutrition get nutrition => Nutrition(j['nutrition'] as Json);
}

extension type Meal(Json j) {
  int get id => j['id'] as int;
  Option get type => Option(j['type'] as Json);
  String get name => j['name'] as String;
  String? get description => j['description'] as String?;
  String? get imageUrl => j['image_url'] as String?;
  bool get done => j['completed_today'] as bool;
  set done(bool v) => j['completed_today'] = v;
  Nutrition get nutrition => Nutrition(j['nutrition'] as Json);
  List<Food> get foods => _list(j['foods'], Food.new);
}

extension type Diet(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String get description => j['description'] as String;
  String? get imageUrl => j['image_url'] as String?;
  Category get category => Category(j['category'] as Json);
  bool get isFavorite => j['is_favorite'] as bool? ?? false;
  Nutrition get nutrition => Nutrition(j['nutrition'] as Json);
  List<Meal> get meals => _list(j['meals'], Meal.new);
}

extension type DayStats(Json j) {
  int? get steps => j['steps'] as int?;
  int get stepsTarget => j['steps_target'] as int;
  int get water => j['water_ml'] as int;
  int get waterTarget => j['water_target_ml'] as int;
}

extension type Product(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String get description => j['description'] as String;
  double get price => double.parse('${j['price']}');
  String get currency => j['currency'] as String;
  bool get available => j['is_available'] as bool;
  String? get imageUrl => j['image_url'] as String?;
  Category get category => Category(j['category'] as Json);
}

extension type Author(Json j) {
  int get id => j['id'] as int;
  String get name => j['name'] as String;
  String? get photoUrl => j['photo_url'] as String?;
  bool get isMe => j['is_me'] as bool? ?? false;
}

extension type Post(Json j) {
  int get id => j['id'] as int;
  String get body => j['body'] as String;
  Author get author => Author(j['author'] as Json);
  int get likes => j['likes_count'] as int;
  int get comments => j['comments_count'] as int;
  bool get liked => j['is_liked'] as bool;
  bool get bookmarked => j['is_bookmarked'] as bool;
  DateTime get createdAt => _moment(j['created_at']);
}

extension type Comment(Json j) {
  int get id => j['id'] as int;
  String get body => j['body'] as String;
  Author get author => Author(j['author'] as Json);
  DateTime get createdAt => _moment(j['created_at']);
}

extension type ScheduleEntry(Json j) {
  int get id => j['id'] as int;
  String get title => j['title'] as String;
  String? get notes => j['notes'] as String?;
  DateTime get date => _day(j['date']);
  String? get time => j['time'] as String?;
  int? get remindBefore => j['remind_minutes_before'] as int?;
  int? get workoutId => j['workout_plan_id'] as int?;
  int? get dayNumber => j['day_number'] as int?;
  bool get byCoach => j['planned_by_coach'] as bool;
  bool get done => j['completed_at'] != null;
}

extension type Reminder(Json j) {
  int get id => j['id'] as int;
  Option get type => Option(j['type'] as Json);
  String? get title => j['title'] as String?;
  String get time => j['time'] as String;
  List<int> get days => (j['days'] as List).cast<int>();
  bool get active => j['is_active'] as bool;
}

extension type DoneExercise(Json j) {
  String get name => j['name'] as String;
  int? get sets => j['sets'] as int?;
  int? get reps => j['reps'] as int?;
  double? get weightKg => _double(j['weight_kg']);
  int? get seconds => j['duration_seconds'] as int?;
  DateTime get day => _day(j['completed_on']);
}

extension type DoneWorkout(Json j) {
  String get name => j['name'] as String;
  int? get minutes => j['duration_minutes'] as int?;
  int? get calories => j['calories_burned'] as int?;
  DateTime get day => _day(j['completed_on']);
  List<DoneExercise> get exercises => _list(j['exercises'], DoneExercise.new);
}

extension type Blog(Json j) {
  int get id => j['id'] as int;
  String get title => j['title'] as String;
  String get excerpt => j['excerpt'] as String;
  String? get content => j['content'] as String?;
  String? get imageUrl => j['image_url'] as String?;
  Category get category => Category(j['category'] as Json);
  DateTime get publishedAt => _moment(j['published_at']);
}

extension type Notice(Json j) {
  int get id => j['id'] as int;
  String get title => j['title'] as String;
  String get message => j['message'] as String;
  bool get read => j['is_read'] as bool;
  DateTime get createdAt => _moment(j['created_at']);
}

extension type ChatMessage(Json j) {
  bool get mine => j['role'] == 'user';
  String get text => j['content'] as String;
}

extension type MetricDay(Json j) {
  DateTime get date => _day(j['date']);
  int? get steps => j['steps'] as int?;
  int get water => j['water_ml'] as int;
  int get workouts => j['workouts_completed'] as int;
}

extension type Metrics(Json j) {
  List<({DateTime date, double kg})> get weights => [
    for (final w in (j['weight'] as Json)['history'] as List) (date: _day((w as Json)['date']), kg: _double(w['weight_kg'])!),
  ];
  double? get currentKg => _double((j['weight'] as Json)['current_kg']);
  double? get targetKg => _double((j['weight'] as Json)['target_kg']);
  double? get changeKg => _double((j['weight'] as Json)['change_kg']);
  int get workouts => (j['workouts'] as Json)['completed'] as int;
  int get minutes => (j['workouts'] as Json)['minutes'] as int;
  int? get completion => (j['workouts'] as Json)['completion_percent'] as int?;
  List<MetricDay> get daily => _list(j['daily'], MetricDay.new);
}

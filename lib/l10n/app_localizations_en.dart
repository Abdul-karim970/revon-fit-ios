// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get open => 'Open';

  @override
  String get all => 'All';

  @override
  String get clear => 'Clear';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get more => 'More options';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Please fill this in.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get finish => 'Finish';

  @override
  String get skip => 'Skip';

  @override
  String get leave => 'Leave';

  @override
  String get send => 'Send';

  @override
  String get share => 'Share';

  @override
  String get seeAll => 'See all';

  @override
  String get search => 'Search';

  @override
  String get today => 'Today';

  @override
  String get time => 'Time';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noData => 'No data yet';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String get errorOffline => 'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout => 'This is taking too long. Please try again.';

  @override
  String get errorBlocked => 'The server did not answer as expected. Please try again in a minute.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get cannotOpenLink => 'No app on this phone can open this.';

  @override
  String get cannotUndo => 'This cannot be undone.';

  @override
  String get firebaseMissingTitle => 'Firebase is not set up yet';

  @override
  String get firebaseMissingText =>
      'Run “flutterfire configure” in the project folder, then start the app again. The steps are in README.md.';

  @override
  String get welcomeText => 'Workouts, meals and a coach that knows your goal.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get createAccount => 'Create account';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get logoutAsk => 'Log out of your account?';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get passwordsDiffer => 'The passwords are not the same.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get enterEmailFirst => 'Enter your email first.';

  @override
  String get resetSent => 'If this email has an account, a link to set a new password is on its way.';

  @override
  String get authWrongPassword => 'The email or password is not correct.';

  @override
  String get authEmailInUse => 'This email already has an account. Log in instead.';

  @override
  String get authWeakPassword => 'This password is too easy to guess. Choose a longer one.';

  @override
  String get authBadEmail => 'Enter a valid email address.';

  @override
  String get authTooMany => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authOtherMethod => 'This email signs in another way. Use the method you chose the first time.';

  @override
  String get authFailed => 'Signing in did not work. Please try again.';

  @override
  String get verifyEmailTitle => 'Confirm your email';

  @override
  String verifyEmailText(String email) {
    return 'We sent a link to $email. Open it, then come back here.';
  }

  @override
  String get iVerified => 'I have confirmed it';

  @override
  String get sendAgain => 'Send again';

  @override
  String get emailSent => 'Email sent.';

  @override
  String get emailVerified => 'Your email is confirmed.';

  @override
  String get notVerifiedYet => 'Not confirmed yet. Open the link in the email first.';

  @override
  String stepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get aboutYou => 'About you';

  @override
  String get yourBody => 'Your body';

  @override
  String get yourGoal => 'What is your goal?';

  @override
  String get yourTraining => 'Your training';

  @override
  String get gender => 'Gender';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get age => 'Age';

  @override
  String get currentWeight => 'Current weight';

  @override
  String get targetWeight => 'Target weight';

  @override
  String get fitnessGoal => 'Fitness goal';

  @override
  String get activityLevel => 'Activity level';

  @override
  String get workoutExperience => 'Workout experience';

  @override
  String get workoutDays => 'Preferred workout days';

  @override
  String get tabHome => 'Home';

  @override
  String get tabDiet => 'Diet';

  @override
  String get tabShop => 'Shop';

  @override
  String get tabCommunity => 'Community';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get tabProfile => 'Profile';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get unread => 'Unread';

  @override
  String get dailyProgress => 'Daily Tracking Progress';

  @override
  String get stepsCount => 'Steps Count';

  @override
  String get waterIntake => 'Water Intake';

  @override
  String ofTarget(String target) {
    return 'of $target';
  }

  @override
  String ml(String amount) {
    return '$amount ml';
  }

  @override
  String get addGlass => 'Add a 250 ml glass';

  @override
  String get removeGlass => 'Remove a 250 ml glass';

  @override
  String get connect => 'Connect';

  @override
  String get fromYourPhone => 'From your phone';

  @override
  String get noStepsYet => 'No steps recorded today';

  @override
  String get stepsUnsupported => 'This phone does not share steps';

  @override
  String get stepsNotAllowed => 'Steps stay empty until you allow access to your step data.';

  @override
  String get assignedWorkout => 'Assigned Workout';

  @override
  String get assignedDiet => 'Assigned Diet';

  @override
  String get noAssignedWorkout => 'You have no assigned workout right now.';

  @override
  String get noAssignedDiet => 'You have no assigned diet right now.';

  @override
  String get bodyParts => 'Body Parts Exercises';

  @override
  String get byEquipment => 'Exercises by Equipment';

  @override
  String get workouts => 'Workouts';

  @override
  String get exercises => 'Exercises';

  @override
  String get diets => 'Diets';

  @override
  String get searchHint => 'Exercises, workouts, diets';

  @override
  String get searchStart => 'Type at least two letters';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get searchWorkouts => 'Search workouts';

  @override
  String get searchDiets => 'Search diets';

  @override
  String get searchProducts => 'Search products';

  @override
  String get noExercises => 'No exercises found';

  @override
  String get noWorkouts => 'No workouts found';

  @override
  String get noDiets => 'No diets found';

  @override
  String get noProducts => 'No products found';

  @override
  String get instructions => 'Instructions';

  @override
  String get watchVideo => 'Watch video';

  @override
  String get videoFailed => 'The video did not load. Try again';

  @override
  String get askAboutExercise => 'Ask the assistant about this';

  @override
  String get logExercise => 'Log this exercise';

  @override
  String get exerciseSaved => 'Saved to your exercise history.';

  @override
  String get whatDidYouDo => 'What did you do?';

  @override
  String get sets => 'Sets';

  @override
  String get reps => 'Reps';

  @override
  String setsReps(int sets, String reps) {
    return '$sets × $reps';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n sets', one: '1 set');
    return '$_temp0';
  }

  @override
  String repsCount(String reps) {
    return '$reps reps';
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
    return '$n s rest';
  }

  @override
  String kcal(String amount) {
    return '$amount kcal';
  }

  @override
  String kcalPerDay(String amount) {
    return '$amount kcal a day';
  }

  @override
  String daysPerWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days a week', one: '1 day a week');
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String dayNumber(int n) {
    return 'Day $n';
  }

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String get workoutDone => 'Well done! Your workout is saved.';

  @override
  String get finishEarly => 'Finish now?';

  @override
  String finishEarlyText(int done, int total) {
    return 'You completed $done of $total exercises. Only those are saved.';
  }

  @override
  String get leaveWorkout => 'Leave this workout?';

  @override
  String get leaveWorkoutText => 'What you have done so far will not be saved.';

  @override
  String get rest => 'Rest';

  @override
  String get completed => 'Completed';

  @override
  String get notCompleted => 'Not completed';

  @override
  String get markCompleted => 'Mark as completed';

  @override
  String get featured => 'Featured';

  @override
  String get meals => 'Meals';

  @override
  String get noMeals => 'This diet has no meals yet.';

  @override
  String get markEaten => 'Mark meal as completed';

  @override
  String get markNotEaten => 'Mark meal as not completed';

  @override
  String get totalPerDay => 'Total per day';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Carbs';

  @override
  String get fat => 'Fat';

  @override
  String mealTotals(String kcal, String protein, String carbs, String fat) {
    return '$kcal kcal · $protein g protein · $carbs g carbs · $fat g fat';
  }

  @override
  String get inStock => 'Available';

  @override
  String get outOfStock => 'Not available';

  @override
  String get newPost => 'New post';

  @override
  String get post => 'Post';

  @override
  String get postHint => 'Share your progress or ask a question';

  @override
  String get publish => 'Publish';

  @override
  String get noPosts => 'No posts yet';

  @override
  String get noPostsText => 'Be the first to share something.';

  @override
  String get like => 'Like';

  @override
  String get unlike => 'Remove like';

  @override
  String get bookmark => 'Save post';

  @override
  String get removeBookmark => 'Remove from saved posts';

  @override
  String get comments => 'Comments';

  @override
  String get noComments => 'No comments yet.';

  @override
  String get writeComment => 'Write a comment';

  @override
  String get deletePost => 'Delete this post?';

  @override
  String get deleteComment => 'Delete this comment?';

  @override
  String get report => 'Report';

  @override
  String get reportWhy => 'What is wrong with it?';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Unblock';

  @override
  String blockPerson(String name) {
    return 'Block $name';
  }

  @override
  String get blockText => 'You will no longer see each other’s posts and comments. You can undo this in Settings.';

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get nobodyBlocked => 'You have not blocked anyone';

  @override
  String get postBookmarks => 'Post Bookmarks';

  @override
  String get noBookmarks => 'No saved posts yet';

  @override
  String get addToCalendar => 'Add to schedule';

  @override
  String get removeFromCalendar => 'Remove this from your schedule?';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nothingPlanned => 'Nothing planned for this day.';

  @override
  String plannedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n planned', one: '1 planned', zero: 'Nothing planned');
    return '$_temp0';
  }

  @override
  String get byCoach => 'Planned by your coach';

  @override
  String get workoutPlan => 'Workout plan';

  @override
  String get otherActivity => 'Other activity';

  @override
  String get activityName => 'Activity';

  @override
  String get activityHint => 'For example: evening walk';

  @override
  String get addTime => 'Add a time';

  @override
  String get reminder => 'Reminder';

  @override
  String get noReminder => 'No reminder';

  @override
  String get atStart => 'At the start time';

  @override
  String minutesBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutes before', one: '1 minute before');
    return '$_temp0';
  }

  @override
  String get notes => 'Notes';

  @override
  String get workoutHistory => 'Workout History';

  @override
  String get exerciseHistory => 'Exercise History';

  @override
  String get noHistory => 'Nothing here yet';

  @override
  String get noHistoryText => 'What you complete shows up here.';

  @override
  String get aiAssistant => 'AI fitness assistant';

  @override
  String get aiOff => 'The assistant is not available right now.';

  @override
  String get aiDisclaimer => 'The assistant can make mistakes and does not replace a doctor.';

  @override
  String get askAnything => 'Ask about training or food';

  @override
  String get thinking => 'Thinking…';

  @override
  String get conversations => 'Conversations';

  @override
  String get newConversation => 'New conversation';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String askExplain(String name) {
    return 'Explain “$name” to me';
  }

  @override
  String get askToday => 'What workout should I do today?';

  @override
  String get askEat => 'What can I eat after training?';

  @override
  String get askMuscle => 'How do I build muscle?';

  @override
  String get askProgress => 'How is my progress this week?';

  @override
  String messagesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n messages left today.',
      one: '1 message left today.',
      zero: 'No messages left today.',
    );
    return '$_temp0';
  }

  @override
  String get metrics => 'Metrics';

  @override
  String get recordWeight => 'Record weight';

  @override
  String now(String value) {
    return 'Now $value';
  }

  @override
  String target(String value) {
    return 'Target $value';
  }

  @override
  String change(String value) {
    return 'Change $value';
  }

  @override
  String get workoutsCompleted => 'Workouts completed';

  @override
  String workoutCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n workouts', one: '1 workout');
    return '$_temp0';
  }

  @override
  String planCompletion(int percent) {
    return '$percent% of your plan';
  }

  @override
  String get steps => 'Steps';

  @override
  String stepCount(String n) {
    return '$n steps';
  }

  @override
  String get stepsAverage => 'Steps, daily average per week';

  @override
  String get waterAverage => 'Water, daily average per week';

  @override
  String get assignedWorkoutDiet => 'Assigned Workout and Diet';

  @override
  String get favorites => 'Favorite Workouts and Nutrition';

  @override
  String get noFavorites => 'No favorites yet';

  @override
  String get noFavoritesText => 'Tap the heart on a workout or diet to keep it here.';

  @override
  String get dailyReminders => 'Daily Reminders';

  @override
  String get newReminder => 'New reminder';

  @override
  String get noReminders => 'No reminders yet';

  @override
  String get noRemindersText => 'Add one for water, meals, workouts or your weight.';

  @override
  String get reminderText => 'Text of the reminder';

  @override
  String get repeatOn => 'Repeat on';

  @override
  String get everyDay => 'Every day';

  @override
  String get deleteReminder => 'Delete this reminder?';

  @override
  String get blogs => 'Blogs';

  @override
  String get noBlogs => 'No articles yet';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get privacyTitle => 'Privacy and account';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteAccountAsk => 'Delete your account?';

  @override
  String get deleteAccountText =>
      'Request deletion of your account and associated data. If any step fails, sign in again to retry. Some records may be retained where required; deletion is complete only after the service confirms it.';

  @override
  String get confirmWithPassword => 'Enter your password to confirm';

  @override
  String get accountDeleted => 'Your profile and sign-in were removed. Complete data deletion still requires service confirmation.';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get choosePhoto => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get aboutApp => 'About App';

  @override
  String get aboutDefault => 'Revon Fit AI helps you train, eat well and follow your progress.';

  @override
  String get terms => 'Terms of use';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get licenses => 'Open source licenses';
}

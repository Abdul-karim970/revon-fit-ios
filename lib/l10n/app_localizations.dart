import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get more;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in.'**
  String get required;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noData;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hoursAgo(int n);

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorBlocked.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer as expected. Please try again in a minute.'**
  String get errorBlocked;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @cannotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this.'**
  String get cannotOpenLink;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @firebaseMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not set up yet'**
  String get firebaseMissingTitle;

  /// No description provided for @firebaseMissingText.
  ///
  /// In en, this message translates to:
  /// **'Run “flutterfire configure” in the project folder, then start the app again. The steps are in README.md.'**
  String get firebaseMissingText;

  /// No description provided for @welcomeText.
  ///
  /// In en, this message translates to:
  /// **'Workouts, meals and a coach that knows your goal.'**
  String get welcomeText;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutAsk.
  ///
  /// In en, this message translates to:
  /// **'Log out of your account?'**
  String get logoutAsk;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords are not the same.'**
  String get passwordsDiffer;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first.'**
  String get enterEmailFirst;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, a link to set a new password is on its way.'**
  String get resetSent;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The email or password is not correct.'**
  String get authWrongPassword;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Log in instead.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too easy to guess. Choose a longer one.'**
  String get authWeakPassword;

  /// No description provided for @authBadEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authBadEmail;

  /// No description provided for @authTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authTooMany;

  /// No description provided for @authOtherMethod.
  ///
  /// In en, this message translates to:
  /// **'This email signs in another way. Use the method you chose the first time.'**
  String get authOtherMethod;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Signing in did not work. Please try again.'**
  String get authFailed;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailText.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it, then come back here.'**
  String verifyEmailText(String email);

  /// No description provided for @iVerified.
  ///
  /// In en, this message translates to:
  /// **'I have confirmed it'**
  String get iVerified;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'Email sent.'**
  String get emailSent;

  /// No description provided for @emailVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is confirmed.'**
  String get emailVerified;

  /// No description provided for @notVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet. Open the link in the email first.'**
  String get notVerifiedYet;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String stepOf(int n, int total);

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @yourBody.
  ///
  /// In en, this message translates to:
  /// **'Your body'**
  String get yourBody;

  /// No description provided for @yourGoal.
  ///
  /// In en, this message translates to:
  /// **'What is your goal?'**
  String get yourGoal;

  /// No description provided for @yourTraining.
  ///
  /// In en, this message translates to:
  /// **'Your training'**
  String get yourTraining;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @currentWeight.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get currentWeight;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get targetWeight;

  /// No description provided for @fitnessGoal.
  ///
  /// In en, this message translates to:
  /// **'Fitness goal'**
  String get fitnessGoal;

  /// No description provided for @activityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity level'**
  String get activityLevel;

  /// No description provided for @workoutExperience.
  ///
  /// In en, this message translates to:
  /// **'Workout experience'**
  String get workoutExperience;

  /// No description provided for @workoutDays.
  ///
  /// In en, this message translates to:
  /// **'Preferred workout days'**
  String get workoutDays;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabDiet.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get tabDiet;

  /// No description provided for @tabShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tabShop;

  /// No description provided for @tabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get tabCommunity;

  /// No description provided for @tabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tabSchedule;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @dailyProgress.
  ///
  /// In en, this message translates to:
  /// **'Daily Tracking Progress'**
  String get dailyProgress;

  /// No description provided for @stepsCount.
  ///
  /// In en, this message translates to:
  /// **'Steps Count'**
  String get stepsCount;

  /// No description provided for @waterIntake.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get waterIntake;

  /// No description provided for @ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String ofTarget(String target);

  /// No description provided for @ml.
  ///
  /// In en, this message translates to:
  /// **'{amount} ml'**
  String ml(String amount);

  /// No description provided for @addGlass.
  ///
  /// In en, this message translates to:
  /// **'Add a 250 ml glass'**
  String get addGlass;

  /// No description provided for @removeGlass.
  ///
  /// In en, this message translates to:
  /// **'Remove a 250 ml glass'**
  String get removeGlass;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @fromYourPhone.
  ///
  /// In en, this message translates to:
  /// **'From your phone'**
  String get fromYourPhone;

  /// No description provided for @noStepsYet.
  ///
  /// In en, this message translates to:
  /// **'No steps recorded today'**
  String get noStepsYet;

  /// No description provided for @stepsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone does not share steps'**
  String get stepsUnsupported;

  /// No description provided for @stepsNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Steps stay empty until you allow access to your step data.'**
  String get stepsNotAllowed;

  /// No description provided for @assignedWorkout.
  ///
  /// In en, this message translates to:
  /// **'Assigned Workout'**
  String get assignedWorkout;

  /// No description provided for @assignedDiet.
  ///
  /// In en, this message translates to:
  /// **'Assigned Diet'**
  String get assignedDiet;

  /// No description provided for @noAssignedWorkout.
  ///
  /// In en, this message translates to:
  /// **'You have no assigned workout right now.'**
  String get noAssignedWorkout;

  /// No description provided for @noAssignedDiet.
  ///
  /// In en, this message translates to:
  /// **'You have no assigned diet right now.'**
  String get noAssignedDiet;

  /// No description provided for @bodyParts.
  ///
  /// In en, this message translates to:
  /// **'Body Parts Exercises'**
  String get bodyParts;

  /// No description provided for @byEquipment.
  ///
  /// In en, this message translates to:
  /// **'Exercises by Equipment'**
  String get byEquipment;

  /// No description provided for @workouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workouts;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @diets.
  ///
  /// In en, this message translates to:
  /// **'Diets'**
  String get diets;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Exercises, workouts, diets'**
  String get searchHint;

  /// No description provided for @searchStart.
  ///
  /// In en, this message translates to:
  /// **'Type at least two letters'**
  String get searchStart;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @searchWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Search workouts'**
  String get searchWorkouts;

  /// No description provided for @searchDiets.
  ///
  /// In en, this message translates to:
  /// **'Search diets'**
  String get searchDiets;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// No description provided for @noExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get noExercises;

  /// No description provided for @noWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts found'**
  String get noWorkouts;

  /// No description provided for @noDiets.
  ///
  /// In en, this message translates to:
  /// **'No diets found'**
  String get noDiets;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProducts;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get watchVideo;

  /// No description provided for @videoFailed.
  ///
  /// In en, this message translates to:
  /// **'The video did not load. Try again'**
  String get videoFailed;

  /// No description provided for @askAboutExercise.
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant about this'**
  String get askAboutExercise;

  /// No description provided for @logExercise.
  ///
  /// In en, this message translates to:
  /// **'Log this exercise'**
  String get logExercise;

  /// No description provided for @exerciseSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your exercise history.'**
  String get exerciseSaved;

  /// No description provided for @whatDidYouDo.
  ///
  /// In en, this message translates to:
  /// **'What did you do?'**
  String get whatDidYouDo;

  /// No description provided for @sets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get sets;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @setsReps.
  ///
  /// In en, this message translates to:
  /// **'{sets} × {reps}'**
  String setsReps(int sets, String reps);

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 set} other{{n} sets}}'**
  String setsCount(int n);

  /// No description provided for @repsCount.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String repsCount(String reps);

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds(int n);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutes(int n);

  /// No description provided for @restFor.
  ///
  /// In en, this message translates to:
  /// **'{n} s rest'**
  String restFor(int n);

  /// No description provided for @kcal.
  ///
  /// In en, this message translates to:
  /// **'{amount} kcal'**
  String kcal(String amount);

  /// No description provided for @kcalPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} kcal a day'**
  String kcalPerDay(String amount);

  /// No description provided for @daysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day a week} other{{n} days a week}}'**
  String daysPerWeek(int n);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String days(int n);

  /// No description provided for @dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayNumber(int n);

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get finishWorkout;

  /// No description provided for @workoutDone.
  ///
  /// In en, this message translates to:
  /// **'Well done! Your workout is saved.'**
  String get workoutDone;

  /// No description provided for @finishEarly.
  ///
  /// In en, this message translates to:
  /// **'Finish now?'**
  String get finishEarly;

  /// No description provided for @finishEarlyText.
  ///
  /// In en, this message translates to:
  /// **'You completed {done} of {total} exercises. Only those are saved.'**
  String finishEarlyText(int done, int total);

  /// No description provided for @leaveWorkout.
  ///
  /// In en, this message translates to:
  /// **'Leave this workout?'**
  String get leaveWorkout;

  /// No description provided for @leaveWorkoutText.
  ///
  /// In en, this message translates to:
  /// **'What you have done so far will not be saved.'**
  String get leaveWorkoutText;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @notCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get notCompleted;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get markCompleted;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @meals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get meals;

  /// No description provided for @noMeals.
  ///
  /// In en, this message translates to:
  /// **'This diet has no meals yet.'**
  String get noMeals;

  /// No description provided for @markEaten.
  ///
  /// In en, this message translates to:
  /// **'Mark meal as completed'**
  String get markEaten;

  /// No description provided for @markNotEaten.
  ///
  /// In en, this message translates to:
  /// **'Mark meal as not completed'**
  String get markNotEaten;

  /// No description provided for @totalPerDay.
  ///
  /// In en, this message translates to:
  /// **'Total per day'**
  String get totalPerDay;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @mealTotals.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal · {protein} g protein · {carbs} g carbs · {fat} g fat'**
  String mealTotals(String kcal, String protein, String carbs, String fat);

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get outOfStock;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get newPost;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @postHint.
  ///
  /// In en, this message translates to:
  /// **'Share your progress or ask a question'**
  String get postHint;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @noPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPosts;

  /// No description provided for @noPostsText.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share something.'**
  String get noPostsText;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @unlike.
  ///
  /// In en, this message translates to:
  /// **'Remove like'**
  String get unlike;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Save post'**
  String get bookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved posts'**
  String get removeBookmark;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get noComments;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get writeComment;

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get deletePost;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get deleteComment;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportWhy.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with it?'**
  String get reportWhy;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockPerson.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String blockPerson(String name);

  /// No description provided for @blockText.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see each other’s posts and comments. You can undo this in Settings.'**
  String get blockText;

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// No description provided for @nobodyBlocked.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone'**
  String get nobodyBlocked;

  /// No description provided for @postBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Post Bookmarks'**
  String get postBookmarks;

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No saved posts yet'**
  String get noBookmarks;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to schedule'**
  String get addToCalendar;

  /// No description provided for @removeFromCalendar.
  ///
  /// In en, this message translates to:
  /// **'Remove this from your schedule?'**
  String get removeFromCalendar;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day.'**
  String get nothingPlanned;

  /// No description provided for @plannedCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing planned} =1{1 planned} other{{n} planned}}'**
  String plannedCount(int n);

  /// No description provided for @byCoach.
  ///
  /// In en, this message translates to:
  /// **'Planned by your coach'**
  String get byCoach;

  /// No description provided for @workoutPlan.
  ///
  /// In en, this message translates to:
  /// **'Workout plan'**
  String get workoutPlan;

  /// No description provided for @otherActivity.
  ///
  /// In en, this message translates to:
  /// **'Other activity'**
  String get otherActivity;

  /// No description provided for @activityName.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityName;

  /// No description provided for @activityHint.
  ///
  /// In en, this message translates to:
  /// **'For example: evening walk'**
  String get activityHint;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get addTime;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @atStart.
  ///
  /// In en, this message translates to:
  /// **'At the start time'**
  String get atStart;

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute before} other{{n} minutes before}}'**
  String minutesBefore(int n);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @workoutHistory.
  ///
  /// In en, this message translates to:
  /// **'Workout History'**
  String get workoutHistory;

  /// No description provided for @exerciseHistory.
  ///
  /// In en, this message translates to:
  /// **'Exercise History'**
  String get exerciseHistory;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get noHistory;

  /// No description provided for @noHistoryText.
  ///
  /// In en, this message translates to:
  /// **'What you complete shows up here.'**
  String get noHistoryText;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI fitness assistant'**
  String get aiAssistant;

  /// No description provided for @aiOff.
  ///
  /// In en, this message translates to:
  /// **'The assistant is not available right now.'**
  String get aiOff;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The assistant can make mistakes and does not replace a doctor.'**
  String get aiDisclaimer;

  /// No description provided for @askAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask about training or food'**
  String get askAnything;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get thinking;

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newConversation;

  /// No description provided for @noConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversations;

  /// No description provided for @askExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain “{name}” to me'**
  String askExplain(String name);

  /// No description provided for @askToday.
  ///
  /// In en, this message translates to:
  /// **'What workout should I do today?'**
  String get askToday;

  /// No description provided for @askEat.
  ///
  /// In en, this message translates to:
  /// **'What can I eat after training?'**
  String get askEat;

  /// No description provided for @askMuscle.
  ///
  /// In en, this message translates to:
  /// **'How do I build muscle?'**
  String get askMuscle;

  /// No description provided for @askProgress.
  ///
  /// In en, this message translates to:
  /// **'How is my progress this week?'**
  String get askProgress;

  /// No description provided for @messagesLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No messages left today.} =1{1 message left today.} other{{n} messages left today.}}'**
  String messagesLeft(int n);

  /// No description provided for @metrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get metrics;

  /// No description provided for @recordWeight.
  ///
  /// In en, this message translates to:
  /// **'Record weight'**
  String get recordWeight;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now {value}'**
  String now(String value);

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target {value}'**
  String target(String value);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change {value}'**
  String change(String value);

  /// No description provided for @workoutsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Workouts completed'**
  String get workoutsCompleted;

  /// No description provided for @workoutCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 workout} other{{n} workouts}}'**
  String workoutCount(int n);

  /// No description provided for @planCompletion.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your plan'**
  String planCompletion(int percent);

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @stepCount.
  ///
  /// In en, this message translates to:
  /// **'{n} steps'**
  String stepCount(String n);

  /// No description provided for @stepsAverage.
  ///
  /// In en, this message translates to:
  /// **'Steps, daily average per week'**
  String get stepsAverage;

  /// No description provided for @waterAverage.
  ///
  /// In en, this message translates to:
  /// **'Water, daily average per week'**
  String get waterAverage;

  /// No description provided for @assignedWorkoutDiet.
  ///
  /// In en, this message translates to:
  /// **'Assigned Workout and Diet'**
  String get assignedWorkoutDiet;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorite Workouts and Nutrition'**
  String get favorites;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorites;

  /// No description provided for @noFavoritesText.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a workout or diet to keep it here.'**
  String get noFavoritesText;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get dailyReminders;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get newReminder;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noReminders;

  /// No description provided for @noRemindersText.
  ///
  /// In en, this message translates to:
  /// **'Add one for water, meals, workouts or your weight.'**
  String get noRemindersText;

  /// No description provided for @reminderText.
  ///
  /// In en, this message translates to:
  /// **'Text of the reminder'**
  String get reminderText;

  /// No description provided for @repeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get repeatOn;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @deleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete this reminder?'**
  String get deleteReminder;

  /// No description provided for @blogs.
  ///
  /// In en, this message translates to:
  /// **'Blogs'**
  String get blogs;

  /// No description provided for @noBlogs.
  ///
  /// In en, this message translates to:
  /// **'No articles yet'**
  String get noBlogs;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and account'**
  String get privacyTitle;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @deleteAccountAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountAsk;

  /// No description provided for @deleteAccountText.
  ///
  /// In en, this message translates to:
  /// **'Request deletion of your account and associated data. If any step fails, sign in again to retry. Some records may be retained where required; deletion is complete only after the service confirms it.'**
  String get deleteAccountText;

  /// No description provided for @confirmWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get confirmWithPassword;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your profile and sign-in were removed. Complete data deletion still requires service confirmation.'**
  String get accountDeleted;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get choosePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @aboutDefault.
  ///
  /// In en, this message translates to:
  /// **'Revon Fit AI helps you train, eat well and follow your progress.'**
  String get aboutDefault;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get terms;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

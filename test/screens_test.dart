import 'dart:convert';

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:revon_fit/app.dart';
import 'package:revon_fit/core/api.dart';
import 'package:revon_fit/core/models.dart';
import 'package:revon_fit/core/session.dart';
import 'package:revon_fit/core/steps.dart';
import 'package:revon_fit/features/community/safety.dart';
import 'package:revon_fit/screens/auth.dart';
import 'package:revon_fit/screens/blogs.dart';
import 'package:revon_fit/screens/chat.dart';
import 'package:revon_fit/screens/community.dart';
import 'package:revon_fit/screens/diet.dart';
import 'package:revon_fit/screens/exercises.dart';
import 'package:revon_fit/screens/history.dart';
import 'package:revon_fit/screens/home.dart';
import 'package:revon_fit/screens/metrics.dart';
import 'package:revon_fit/screens/notifications.dart';
import 'package:revon_fit/screens/onboarding.dart';
import 'package:revon_fit/screens/profile.dart';
import 'package:revon_fit/screens/reminders.dart';
import 'package:revon_fit/screens/schedule.dart';
import 'package:revon_fit/screens/search.dart';
import 'package:revon_fit/screens/settings.dart';
import 'package:revon_fit/screens/shell.dart';
import 'package:revon_fit/screens/shop.dart';
import 'package:revon_fit/screens/workouts.dart';

import 'support/fakes.dart';

/// Every screen, with answers of the real backend, in both languages. Run with --update-goldens to
/// write pictures to test/shots.
final screens = <String, Future<Widget> Function()>{
  'welcome': () async => const WelcomeScreen(),
  'register': () async => const EmailScreen(register: true),
  'login': () async => const EmailScreen(register: false),
  'onboarding': () async => const OnboardingScreen(),
  'shell': () async => const Shell(),
  'search': () async => const SearchScreen(),
  'exercises': () async => const ExerciseListScreen(title: 'Chest', categoryId: 2),
  'exercise': () async => ExerciseScreen(exercise: Exercise(await _one('exercises/1'))),
  'workouts': () async => const WorkoutListScreen(),
  'workout': () async => const WorkoutScreen(id: 1, title: 'Full body basics'),
  'workout_run': () async {
    final w = Workout(await _one('workouts/1'));
    return WorkoutRunScreen(workout: w, day: w.days.first);
  },
  'diets': () async => const DietTab(),
  'diet': () async => const DietScreen(id: 1, title: 'Balanced'),
  'shop': () async => const ShopTab(),
  'product': () async => ProductScreen(product: Product(await _one('products/1'))),
  'community': () async => const CommunityTab(),
  'post': () async => PostScreen(post: Post(await _one('posts/1')), onChanged: (_) {}),
  'write_post': () async => const WritePostScreen(),
  'bookmarks': () async => const BookmarksScreen(),
  'schedule': () async => const ScheduleTab(),
  'schedule_form': () async => const ScheduleFormScreen(),
  'profile': () async => const ProfileTab(),
  'edit_profile': () async => const EditProfileScreen(),
  'assigned': () async => const AssignedScreen(),
  'favorites': () async => const FavoritesScreen(),
  'workout_history': () async => const WorkoutHistoryScreen(),
  'exercise_history': () async => const ExerciseHistoryScreen(),
  'metrics': () async => const MetricsScreen(),
  'reminders': () async => const RemindersScreen(),
  'reminder_form': () async => const ReminderFormScreen(),
  'blogs': () async => const BlogsScreen(),
  'blog': () async => BlogScreen(blog: Blog(await _one('blogs/1'))),
  'settings': () async => const SettingsScreen(),
  'blocked': () async => const BlockedScreen(),
  'about': () async => const AboutScreen(),
  'notifications': () async => const NotificationsScreen(),
  'chat': () async => const ChatScreen(),
  'chat_open': () async => const ChatScreen(conversationId: 1),
  'conversations': () async => const ConversationsScreen(),
};

Future<Json> _one(String path) async => (await session.api.get(path)).map;

/// Outside the test's fake clock, because nothing is pumped yet.
Future<FakeServer> start(WidgetTester tester, {String language = 'en', FakeAuth? auth, FakeSteps? steps}) async =>
    (await tester.runAsync(() => startSession(language: language, auth: auth, steps: steps)))!;

/// Waits until nothing moves any more. Says what keeps moving when that never happens.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) return;
  }
  debugPrintScheduleFrameStacks = true;
  await tester.pump(const Duration(milliseconds: 100));
  debugPrintScheduleFrameStacks = false;
  fail('The screen never stops moving');
}

Future<void> show(WidgetTester tester, Widget? home, {Size size = const Size(390, 844), double text = 1}) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(RevonApp(key: UniqueKey(), home: home));
  await settle(tester);
}

void main() {
  setUpAll(loadFonts);

  for (final language in ['en', 'es']) {
    for (final MapEntry(key: name, value: make) in screens.entries) {
      testWidgets('$name $language', (tester) async {
        await start(tester, language: language);
        await show(tester, await tester.runAsync(make));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.cloud_off_outlined), findsNothing);
        if (autoUpdateGoldenFiles) {
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/${name}_$language.png'));
        }
        // A small phone with larger text. Long, so everything is laid out. An overflow fails the test.
        await show(tester, await tester.runAsync(make), size: const Size(340, 2600), text: 1.4);
      });
    }
  }

  testWidgets('register, onboarding and home', (tester) async {
    final auth = FakeAuth(signedIn: false, provider: 'password');
    final server = await start(tester, auth: auth);
    server.override = (r) => r.url.path.endsWith('auth/session') ? changed('POST auth/session', {'onboarding_completed': false}) : null;
    await show(tester, null);
    await tester.tap(find.text('Continue with email'));
    await settle(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana Torres');
    await tester.enterText(fields.at(1), 'ana@example.com');
    await tester.enterText(fields.at(2), 'secret-123');
    await tester.enterText(fields.at(3), 'different');
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Create account')).onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(tester);
    expect(find.text('The passwords are not the same.'), findsOneWidget);
    expect(auth.calls, isEmpty);

    await tester.enterText(fields.at(3), 'secret-123');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(tester);
    expect(auth.calls, ['register ana@example.com']);
    expect(server.last('POST', 'auth/session').body, containsPair('name', 'Ana Torres'));
    expect(server.last('POST', 'auth/session').headers['Authorization'], 'Bearer token');

    // Step 1: the button stays off until everything needed is there.
    expect(find.text('Step 1 of 4'), findsOneWidget);
    await tester.tap(find.text('Female'));
    await settle(tester);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await tester.tap(find.text('Choose a date'));
    await settle(tester);
    await tester.tap(find.text('OK')); // The year is already chosen.
    await settle(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '168');
    await tester.enterText(find.byType(TextField).at(1), '72,5');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.tap(find.text('Lose Weight'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    for (final label in ['Moderately active', 'Beginner', 'Mon', 'Wed']) {
      await tester.scrollUntilVisible(find.text(label), 120, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text(label));
      await tester.pump();
    }
    await tester.tap(find.text('Finish'));
    await settle(tester);
    final sent = server.last('POST', 'profile/onboarding').body;
    expect(sent, containsPair('weight_kg', 72.5));
    expect(sent, containsPair('target_weight_kg', null));
    expect(sent, containsPair('preferred_workout_days', [1, 3]));
    expect(sent['date_of_birth'], matches(RegExp(r'^\d{4}-\d\d-\d\d$')));
    expect(find.byType(HomeTab), findsOneWidget);
  });

  for (final (kind, id, path) in [
    (ReportKind.post, 41, 'posts/41/report'),
    (ReportKind.comment, 57, 'comments/57/report'),
  ]) {
    testWidgets('report user through $kind content route', (tester) async {
      final server = await start(tester);
      await show(
        tester,
        Scaffold(
          body: PersonMenu(
            author: Author({'id': 9, 'name': 'Luis', 'photo_url': null}),
            kind: kind,
            contentId: id,
            onDelete: () async {},
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await settle(tester);
      await tester.tap(find.text('Report user'));
      await settle(tester);
      expect(find.text('Luis'), findsOneWidget);
      await tester.tap(find.text('Spam'));
      await settle(tester);
      await tester.tap(find.text('Report').last);
      await settle(tester);
      expect(server.last('POST', path).body, {'reason': 'spam'});
    });
  }

  testWidgets('a wrong password is explained', (tester) async {
    await start(tester, language: 'es', auth: FakeAuth(signedIn: false));
    await show(tester, const EmailScreen(register: false));
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'nope');
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await settle(tester);
    expect(find.text('El correo electrónico o la contraseña no son correctos.'), findsOneWidget);
  });

  testWidgets('home adds water and never makes up steps', (tester) async {
    final server = await start(tester, steps: FakeSteps(StepsState.notConnected));
    await show(tester, null);
    expect(find.text('–'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    await tester.tap(find.byTooltip('Add a 250 ml glass'));
    await settle(tester);
    expect(server.last('PUT', 'tracking/water').body, {'add_ml': 250});
    expect(find.text('250 ml'), findsOneWidget);
    expect(server.calls.where((c) => c.path == 'tracking/steps'), isEmpty);
  });

  testWidgets('all six tabs open', (tester) async {
    await start(tester);
    await show(tester, null);
    for (final tab in ['Diet', 'Shop', 'Community', 'Schedule', 'Profile', 'Home']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await settle(tester);
      expect(find.byIcon(Icons.cloud_off_outlined), findsNothing);
    }
  });

  testWidgets('a new page opens after visiting tabs that have buttons', (tester) async {
    await start(tester);
    await show(tester, null);
    for (final tab in ['Community', 'Schedule']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await settle(tester);
    }
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('only finished exercises are saved', (tester) async {
    final server = await start(tester);
    final w = Workout((await tester.runAsync(() => _one('workouts/1')))!);
    final items = w.days.first.items;
    await show(tester, WorkoutRunScreen(workout: w, day: w.days.first));
    await tester.tap(find.text(items.first.exercise.name));
    await tester.pump();
    if (find.text('Skip').evaluate().isNotEmpty) await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.tap(find.text('Finish workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Finish'));
    await settle(tester);
    final sent = server.last('POST', 'workouts/${w.id}/complete').body;
    expect([for (final e in sent['exercises'] as List) (e as Json)['exercise_id']], [items.first.exercise.id]);
    expect(sent['duration_minutes'], 1);
  });

  testWidgets('a meal is marked, and put back when the server refuses', (tester) async {
    final server = await start(tester);
    await show(tester, const DietScreen(id: 1, title: 'Balanced'), size: const Size(390, 2600));
    final before = find.byTooltip('Mark meal as not completed').evaluate().length;
    server.override = (_) =>
        http.Response(jsonEncode({'success': false, 'code': 'server_error', 'message': 'Broken', 'errors': null}), 500);
    await tester.tap(find.byTooltip('Mark meal as completed').first);
    await settle(tester);
    expect(find.text('Broken'), findsOneWidget);
    expect(find.byTooltip('Mark meal as not completed').evaluate().length, before);
    server.override = null;
    await tester.tap(find.byTooltip('Mark meal as completed').first);
    await settle(tester);
    expect(find.byTooltip('Mark meal as not completed').evaluate().length, before + 1);
  });

  testWidgets('the assistant answers and keeps the question when it fails', (tester) async {
    final server = await start(tester);
    await show(tester, const ChatScreen());
    server.override = (r) => r.url.path.endsWith('messages')
        ? http.Response(jsonEncode({'success': false, 'code': 'ai_unavailable', 'message': 'Try later', 'errors': null}), 503)
        : null;
    await tester.enterText(find.byType(TextField), 'Hello coach');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);
    expect(find.text('Try later'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Hello coach');
    server.override = null;
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);
    expect(server.calls.where((c) => c.method == 'POST' && c.path.endsWith('conversations')), hasLength(1));
    expect(server.calls.last.body, {'message': 'Hello coach'});
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('switching the language changes everything at once', (tester) async {
    final server = await start(tester);
    await show(tester, null);
    server.override = (r) =>
        r.method == 'PUT' && r.url.path.endsWith('/profile') ? changed('PUT profile', {'locale': 'es'}, language: 'es') : null;
    Shell.tab.value = 5;
    await settle(tester);
    await tester.ensureVisible(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Español'));
    await settle(tester);
    expect(find.text('Configuración'), findsOneWidget);
    expect(server.calls.last.headers['Accept-Language'], 'es');
  });

  testWidgets('deleting the account removes it on the server and at Firebase', (tester) async {
    final auth = FakeAuth(provider: 'password');
    final server = await start(tester, auth: auth);
    await show(tester, null);
    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())).ignore();
    await settle(tester);
    await tester.tap(find.text('Delete my account'));
    await settle(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'secret-123');
    await tester.pump();
    await tester.tap(find.text('Delete my account').last);
    await settle(tester);
    expect(auth.calls, ['confirm secret-123', 'delete']);
    expect(server.calls.map((c) => '${c.method} ${c.path}'), contains('DELETE profile'));
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}

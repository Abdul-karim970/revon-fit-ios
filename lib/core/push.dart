// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app.dart';
import '../screens/notifications.dart';
import '../screens/shell.dart';
import 'api.dart';
import 'session.dart';

abstract final class Push {
  static final _listeners = <StreamSubscription<dynamic>>[];
  static String? _token;
  static Future<void> _pending = Future.value();

  // Keep native token rotation and registration ordered across account changes.
  static Future<void> _queue(Future<void> Function() work) {
    final result = _pending.then((_) => work());
    _pending = result.catchError((Object _) {});
    return result;
  }

  static bool _active(int epoch) => session.current(epoch) && session.uid != null && session.stage == Stage.ready;

  static Future<void> start() async {
    if (Firebase.apps.isEmpty) return;
    final epoch = session.generation;
    final owner = session.uid;
    if (!_active(epoch)) return;
    final api = session.api;
    final messaging = FirebaseMessaging.instance;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_active(epoch)) return;
      final key = 'push.reminders.$owner';
      if (prefs.getBool(key) == null) {
        final context = navigatorKey.currentContext;
        if (context == null) return;
        final es = session.languageCode == 'es';
        final allow = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
          title: Text(es ? '¿Activar notificaciones?' : 'Enable notifications?'),
          content: Text(es ? 'Recibe avisos de Revon Fit en este dispositivo. Puedes seguir usando la app sin ellos.' :
            'Receive Revon Fit alerts on this device. You can keep using the app without them.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(es ? 'Ahora no' : 'Not now')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(es ? 'Continuar' : 'Continue')),
          ],
        ));
        if (!_active(epoch) || allow == null) return;
        await prefs.setBool(key, allow);
        if (!allow || !_active(epoch)) return;
        await messaging.requestPermission();
      }
      if (prefs.getBool(key) != true || !_active(epoch)) return;
      bool permitted(NotificationSettings settings) =>
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;

      Future<void> register(String? token) async {
        if (!_active(epoch) || token == null || !permitted(await messaging.getNotificationSettings()) || !_active(epoch)) return;
        _token = token;
        await api.post('devices', {'fcm_token': token, 'platform': Platform.isIOS ? 'ios' : 'android'});
      }

      await _queue(() async {
        if (!_active(epoch) || _listeners.isNotEmpty || !permitted(await messaging.getNotificationSettings()) || !_active(epoch)) return;
        // A failed offline deletion leaves this marker. Rotate before any new binding.
        if (prefs.getString('push.owner') != owner) {
          await messaging.deleteToken();
          if (!_active(epoch) || !await prefs.setString('push.owner', owner!)) return;
        }
        if (!_active(epoch)) return;
        _listeners.addAll([
          messaging.onTokenRefresh.listen((token) => _queue(() => register(token)).ignore()),
          FirebaseMessaging.onMessage.listen((message) {
            if (accepts(message.data, epoch)) session.changed();
          }),
          FirebaseMessaging.onMessageOpenedApp.listen((message) => _open(message, epoch)),
        ]);
        await register(await messaging.getToken());
        final initial = await messaging.getInitialMessage();
        if (initial != null) _open(initial, epoch);
      });
    } catch (_) {
      // The signed-in inbox and schedules remain available offline or on denial.
    }
  }

  static bool accepts(Map<String, dynamic> data, int epoch) =>
      _active(epoch) && data['recipient_uid'] == session.uid;

  static void _open(RemoteMessage message, int epoch) {
    if (!accepts(message.data, epoch)) return;
    if (message.data['type'] == 'schedule') {
      navigatorKey.currentState?.popUntil((r) => r.isFirst);
      Shell.tab.value = Shell.schedule;
    } else if (message.data.containsKey('notification_id')) {
      navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
    }
  }

  static Future<void> stop(Api departing) async {
    final listeners = _listeners.toList();
    _listeners.clear();
    final token = _token;
    _token = null;
    await Future.wait([
      for (final listener in listeners) listener.cancel(),
      // Logout and token deletion must each run even when the other fails.
      departing.post('auth/logout', {'fcm_token': ?token}).then<void>((_) {}).catchError((Object _) {}),
      if (Firebase.apps.isNotEmpty) _queue(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('push.owner');
        await FirebaseMessaging.instance.deleteToken();
      }).catchError((Object _) {}),
    ]);
  }
}

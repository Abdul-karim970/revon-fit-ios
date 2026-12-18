import 'dart:io';

import 'package:health/health.dart';

import '../features/health/step_consent.dart';
import 'session.dart';

enum StepsState { notConnected, connected, unsupported }

/// Steps counted by the phone. Tests use a fake.
abstract class StepSource {
  Future<StepsState> state();

  /// Ask for permission. Returns false when the user says no.
  Future<bool> connect();

  /// Send today's and yesterday's totals to the backend. Never invents a number.
  Future<void> sync();

  Future<void> disconnect() async {}
}

/// Health Connect on Android, Apple Health on iPhone.
class PhoneSteps implements StepSource {
  static const _types = [HealthDataType.STEPS];
  static const _access = [HealthDataAccess.READ];
  final _health = Health();
  final consent = StepConsent();
  bool _ready = false;

  Future<void> _configure() async {
    if (_ready) return;
    await _health.configure();
    _ready = true;
  }

  @override
  Future<StepsState> state() async {
    try {
      final uid = session.uid;
      if (uid == null || !await consent.granted(uid)) return StepsState.notConnected;
      await _configure();
      if (Platform.isAndroid) {
        final status = await _health.getHealthConnectSdkStatus();
        if (status == HealthConnectSdkStatus.sdkUnavailable) return StepsState.unsupported;
        if (status != HealthConnectSdkStatus.sdkAvailable) return StepsState.notConnected;
        final allowed = await _health.hasPermissions(_types, permissions: _access) ?? false;
        return allowed ? StepsState.connected : StepsState.notConnected;
      }
      // HealthKit does not disclose read authorization. Connected means the
      // account opted in and requested system access, not a verified grant.
      return await consent.systemRequested(uid) ? StepsState.connected : StepsState.notConnected;
    } catch (_) {
      return StepsState.unsupported;
    }
  }

  @override
  Future<bool> connect() async {
    final uid = session.uid;
    final epoch = session.generation;
    if (uid == null || !await consent.granted(uid)) return false;
    await _configure();
    if (Platform.isAndroid && !await _health.isHealthConnectAvailable()) {
      await _health.installHealthConnect();
      return false;
    }
    final allowed = await _health.requestAuthorization(_types, permissions: _access);
    if (!session.current(epoch) || session.uid != uid || !await consent.granted(uid)) return false;
    if (allowed) await consent.markSystemRequested(uid);
    return allowed;
  }

  @override
  Future<void> disconnect() async {
    final uid = session.uid;
    if (uid != null) await consent.withdraw(uid);
  }

  @override
  Future<void> sync() async {
    if (await state() != StepsState.connected) return;
    final uid = session.uid;
    final epoch = session.generation;
    if (uid == null) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    for (final (start, end) in [(yesterday, today), (today, now)]) {
      final steps = await _health.getTotalStepsInInterval(start, end, includeManualEntry: false);
      // The plugin maps missing readings to zero. A zero cannot be proven to
      // be a measured zero, especially when HealthKit read access was denied.
      if (steps <= 0) continue;
      if (!session.current(epoch) || session.uid != uid || !await consent.granted(uid)) return;
      await session.api.put('tracking/steps', {
        'steps': steps,
        'source': Platform.isIOS ? 'apple_health' : 'health_connect',
        'date': start.toIso8601String().substring(0, 10),
      });
    }
  }
}

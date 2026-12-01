import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/iam/application/auth_notifier.dart';

/// Mobile events of the Tracking Plan (report section 8.2.8). MOB-03.
abstract final class MobileEvents {
  static const appOpened = 'app_opened';
  static const sbarSubmitted = 'sbar_submitted';
  static const vitalSignsFormOpened = 'vital_signs_form_opened';
  static const vitalSignsSubmitted = 'vital_signs_submitted';
  static const taskCompleted = 'task_completed';
  static const alertAttended = 'alert_attended';
  static const appError = 'app_error';
}

/// Scripted experiment tasks reported with `task_completed` (M-06 / H-06).
abstract final class ExperimentTasks {
  static const vitalSignsRegistration = 'vital_signs_registration';
  static const sbarHandover = 'sbar_handover';
}

class AnalyticsRecord {
  const AnalyticsRecord({
    required this.event,
    required this.role,
    required this.sessionId,
    required this.timestamp,
    required this.properties,
  });

  final String event;
  final String role;
  final String sessionId;
  final DateTime timestamp;
  final Map<String, Object?> properties;

  String get channel => 'mobile';

  Map<String, Object?> toJson() => {
    'event': event,
    'channel': channel,
    'role': role,
    'session_id': sessionId,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'properties': properties,
  };
}

/// Where events are kept. The default keeps a bounded buffer on the device so the
/// experiment facilitator can export it; a vendor SDK can implement this later.
abstract class AnalyticsSink {
  Future<void> add(AnalyticsRecord record);
}

class DeviceAnalyticsSink implements AnalyticsSink {
  DeviceAnalyticsSink({FlutterSecureStorage? storage, this.limit = 500})
    : _storage = storage ?? const FlutterSecureStorage();

  static const storageKey = 'nurse_pulse_analytics_events';
  final FlutterSecureStorage _storage;
  final int limit;
  Future<void> _writes = Future.value();

  @override
  Future<void> add(AnalyticsRecord record) {
    _writes = _writes.then((_) async {
      try {
        final raw = await _storage.read(key: storageKey);
        final list = raw == null ? <Object?>[] : (jsonDecode(raw) as List);
        list.add(record.toJson());
        final bounded = list.length > limit
            ? list.sublist(list.length - limit)
            : list;
        await _storage.write(key: storageKey, value: jsonEncode(bounded));
      } catch (_) {
        // Tracking must never break a clinical flow.
      }
    });
    return _writes;
  }

  /// JSON export for the experiment sessions.
  Future<String> export() async => await _storage.read(key: storageKey) ?? '[]';
}

final _forbiddenProperty = RegExp(
  r'name|document|dni|email|phone|diagnosis|patient_?id|address',
  caseSensitive: false,
);

/// Pseudonymous patient reference (8.2.8 privacy rule), never the id itself.
String patientRef(String patientId) {
  var hash = 0x811c9dc5;
  for (final unit in utf8.encode('np-$patientId')) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return 'p_${hash.toRadixString(36)}';
}

class AnalyticsService {
  AnalyticsService({
    required this.sink,
    required this.role,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AnalyticsSink sink;
  final String Function() role;
  final DateTime Function() _clock;
  final String sessionId =
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
  final List<AnalyticsRecord> _recent = [];

  /// Last events of this session (most recent last), for tests and debugging.
  List<AnalyticsRecord> get recent => List.unmodifiable(_recent);

  void track(String event, [Map<String, Object?> properties = const {}]) {
    final clean = <String, Object?>{
      for (final entry in properties.entries)
        if (!_forbiddenProperty.hasMatch(entry.key)) entry.key: entry.value,
    };
    final record = AnalyticsRecord(
      event: event,
      role: role(),
      sessionId: sessionId,
      timestamp: _clock(),
      properties: clean,
    );
    _recent.add(record);
    if (_recent.length > 200) _recent.removeAt(0);
    if (kDebugMode) debugPrint('[analytics] $event $clean');
    sink.add(record);
  }
}

final analyticsSinkProvider = Provider<AnalyticsSink>(
  (ref) => DeviceAnalyticsSink(),
);

final analyticsProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(
    sink: ref.watch(analyticsSinkProvider),
    role: () => ref.read(authNotifierProvider).user?.primaryRole ?? 'anonymous',
  ),
);

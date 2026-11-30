import 'package:flutter_test/flutter_test.dart';
import 'package:nurse_pulse_app/core/analytics/analytics.dart';

class MemorySink implements AnalyticsSink {
  final records = <AnalyticsRecord>[];
  @override
  Future<void> add(AnalyticsRecord record) async => records.add(record);
}

/// MOB-03: tracking-plan events (8.2.8) with channel, role and no personal data.
void main() {
  test('records event with mobile channel, role, session and timestamp', () {
    final sink = MemorySink();
    final analytics = AnalyticsService(
      sink: sink,
      role: () => 'ROLE_NURSE',
      clock: () => DateTime.utc(2026, 11, 30, 10),
    );

    analytics.track(MobileEvents.vitalSignsSubmitted, {
      'validation_errors': 1,
      'duration_ms': 4200,
    });

    final json = sink.records.single.toJson();
    expect(json['event'], 'vital_signs_submitted');
    expect(json['channel'], 'mobile');
    expect(json['role'], 'ROLE_NURSE');
    expect(json['session_id'], isNotEmpty);
    expect(json['timestamp'], '2026-11-30T10:00:00.000Z');
    expect(json['properties'], {'validation_errors': 1, 'duration_ms': 4200});
  });

  test('drops properties that could identify a patient', () {
    final sink = MemorySink();
    AnalyticsService(sink: sink, role: () => 'ROLE_DOCTOR').track(
      MobileEvents.taskCompleted,
      {
        'task_id': ExperimentTasks.sbarHandover,
        'patientName': 'Nombre Real',
        'documentNumber': '12345678',
        'patient_id': '7',
      },
    );
    expect(sink.records.single.properties, {'task_id': 'sbar_handover'});
  });

  test(
    'pseudonymous patient reference is stable and does not expose the id',
    () {
      expect(patientRef('12'), patientRef('12'));
      expect(patientRef('12'), isNot(contains('12')));
      expect(patientRef('12'), isNot(patientRef('13')));
    },
  );

  test('event names follow the tracking plan', () {
    expect(
      [
        MobileEvents.appOpened,
        MobileEvents.sbarSubmitted,
        MobileEvents.vitalSignsFormOpened,
        MobileEvents.vitalSignsSubmitted,
        MobileEvents.taskCompleted,
        MobileEvents.alertAttended,
        MobileEvents.appError,
      ],
      [
        'app_opened',
        'sbar_submitted',
        'vital_signs_form_opened',
        'vital_signs_submitted',
        'task_completed',
        'alert_attended',
        'app_error',
      ],
    );
  });
}

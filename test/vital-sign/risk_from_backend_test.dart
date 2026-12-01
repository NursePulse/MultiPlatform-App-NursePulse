import 'package:flutter_test/flutter_test.dart';
import 'package:nurse_pulse_app/features/vital_sign/domain/vital_sign.dart';

/// MOB-04: the app shows the risk returned by the backend and never calculates it.
void main() {
  Map<String, dynamic> json({
    required String? risk,
    int heartRate = 78,
    int oxygen = 98,
  }) => {
    'id': 1,
    'patientId': 1,
    'nurseId': 2,
    'heartRate': heartRate,
    'respiratoryRate': 18,
    'systolic': 120,
    'diastolic': 80,
    'oxygenSaturation': oxygen,
    'temperature': 36.5,
    'riskLevel': risk,
    'recordedAt': '2026-11-30T10:00:00Z',
  };

  test('uses the backend risk level as-is', () {
    for (final entry in {
      'LOW': RiskLevel.low,
      'MEDIUM': RiskLevel.medium,
      'HIGH': RiskLevel.high,
      'CRITICAL': RiskLevel.critical,
    }.entries) {
      expect(VitalSign.fromJson(json(risk: entry.key)).riskLevel, entry.value);
    }
  });

  test(
    'does not compute a risk locally when the backend did not assess it',
    () {
      // Values that the old client-side fallback classified as CRITICAL.
      final sign = VitalSign.fromJson(
        json(risk: 'UNASSESSED', heartRate: 140, oxygen: 85),
      );
      expect(sign.riskLevel, RiskLevel.unassessed);
      expect(sign.isHighRisk, isFalse);
    },
  );

  test('a missing risk level is shown as unassessed', () {
    expect(
      VitalSign.fromJson(json(risk: null)).riskLevel,
      RiskLevel.unassessed,
    );
  });

  test('the backend CRITICAL value drives the high-risk follow-up', () {
    // Even with normal-looking values, the server decision is what counts.
    expect(VitalSign.fromJson(json(risk: 'CRITICAL')).isHighRisk, isTrue);
  });
}

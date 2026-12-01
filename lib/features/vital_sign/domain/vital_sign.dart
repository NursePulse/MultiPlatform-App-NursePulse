enum RiskLevel { unassessed, low, medium, high, critical }

extension RiskLevelX on RiskLevel {
  String get label => switch (this) {
    RiskLevel.unassessed => 'Sin evaluar',
    RiskLevel.low => 'Bajo',
    RiskLevel.medium => 'Medio',
    RiskLevel.high => 'Alto',
    RiskLevel.critical => 'Crítico',
  };

  String get wireValue => switch (this) {
    RiskLevel.unassessed => 'UNASSESSED',
    RiskLevel.low => 'LOW',
    RiskLevel.medium => 'MEDIUM',
    RiskLevel.high => 'HIGH',
    RiskLevel.critical => 'CRITICAL',
  };

  static RiskLevel fromWire(String value) => switch (value) {
    'LOW' => RiskLevel.low,
    'MEDIUM' => RiskLevel.medium,
    'HIGH' => RiskLevel.high,
    'CRITICAL' => RiskLevel.critical,
    _ => RiskLevel.unassessed,
  };
}

class VitalSign {
  const VitalSign({
    required this.id,
    required this.patientId,
    required this.nurseId,
    required this.heartRate,
    required this.respiratoryRate,
    required this.systolic,
    required this.diastolic,
    required this.oxygenSaturation,
    required this.temperature,
    required this.riskLevel,
    required this.recordedAt,
    this.observations,
  });

  final String id;
  final String patientId;
  final String nurseId;
  final num heartRate;
  final num respiratoryRate;
  final num systolic;
  final num diastolic;
  final num oxygenSaturation;
  final num temperature;
  final RiskLevel riskLevel;
  final DateTime recordedAt;
  final String? observations;

  factory VitalSign.fromJson(Map<String, dynamic> json) {
    final heartRate = json['heartRate'] as num;
    final respiratoryRate = json['respiratoryRate'] as num;
    final systolic = json['systolic'] as num;
    final diastolic = json['diastolic'] as num;
    final oxygenSaturation = json['oxygenSaturation'] as num;
    final temperature = json['temperature'] as num;

    // MOB-04: the clinical risk is calculated by the backend; the app only shows it.
    final riskLevel = RiskLevelX.fromWire(
      (json['riskLevel'] as String?) ?? 'UNASSESSED',
    );

    return VitalSign(
      id: json['id'].toString(),
      patientId: json['patientId'].toString(),
      nurseId: json['nurseId'].toString(),
      heartRate: heartRate,
      respiratoryRate: respiratoryRate,
      systolic: systolic,
      diastolic: diastolic,
      oxygenSaturation: oxygenSaturation,
      temperature: temperature,
      riskLevel: riskLevel,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      observations: json['observations'] as String?,
    );
  }

  String get bloodPressureFormatted => 'TA $systolic/$diastolic';

  String get heartRateFormatted => 'FC $heartRate';

  String get respiratoryRateFormatted => 'FR $respiratoryRate';

  String get riskLabel => riskLevel.label;

  bool get isCritical => riskLevel == RiskLevel.critical;

  bool get isHighRisk =>
      riskLevel == RiskLevel.critical || riskLevel == RiskLevel.high;
}

/// El contrato exige nurseId. El notifier lo obtiene de la sesión.
class RecordVitalSignCommand {
  const RecordVitalSignCommand({
    required this.patientId,
    required this.nurseId,
    required this.heartRate,
    required this.respiratoryRate,
    required this.systolicPressure,
    required this.diastolicPressure,
    required this.oxygenSaturation,
    required this.temperature,
    this.observations,
  });

  final String patientId;
  final String nurseId;
  final num heartRate;
  final num respiratoryRate;
  final num systolicPressure;
  final num diastolicPressure;
  final num oxygenSaturation;
  final num temperature;
  final String? observations;

  Map<String, dynamic> toJson() => {
    'patientId': int.parse(patientId),
    'nurseId': int.parse(nurseId),
    'heartRate': heartRate,
    'respiratoryRate': respiratoryRate,
    'systolicPressure': systolicPressure,
    'diastolicPressure': diastolicPressure,
    'oxygenSaturation': oxygenSaturation,
    'temperature': temperature,
    if (observations != null && observations!.isNotEmpty)
      'observations': observations,
  };
}

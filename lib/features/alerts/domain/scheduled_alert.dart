class ScheduledAlert {
  const ScheduledAlert({
    required this.id,
    required this.title,
    required this.scheduledAt,
    required this.vibrationEnabled,
    required this.vibrationBursts,
    required this.vibrationDurationMs,
    required this.pauseDurationMs,
    required this.toneEnabled,
  });

  factory ScheduledAlert.fromJson(Map<String, Object?> json) {
    return ScheduledAlert(
      id: json['id']! as int,
      title: json['title']! as String,
      scheduledAt: DateTime.parse(json['scheduledAt']! as String),
      vibrationEnabled: json['vibrationEnabled']! as bool,
      vibrationBursts: json['vibrationBursts']! as int,
      vibrationDurationMs: json['vibrationDurationMs']! as int,
      pauseDurationMs: json['pauseDurationMs']! as int,
      toneEnabled: json['toneEnabled']! as bool,
    );
  }

  final int id;
  final String title;
  final DateTime scheduledAt;
  final bool vibrationEnabled;
  final int vibrationBursts;
  final int vibrationDurationMs;
  final int pauseDurationMs;
  final bool toneEnabled;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'scheduledAt': scheduledAt.toIso8601String(),
    'vibrationEnabled': vibrationEnabled,
    'vibrationBursts': vibrationBursts,
    'vibrationDurationMs': vibrationDurationMs,
    'pauseDurationMs': pauseDurationMs,
    'toneEnabled': toneEnabled,
  };
}

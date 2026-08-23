import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:pingping/features/alerts/data/alert_repository.dart';
import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:pingping/features/alerts/services/alert_scheduler.dart';

class AlertController extends ChangeNotifier {
  AlertController({required this.scheduler, required this.repository});

  final AlertScheduler scheduler;
  final AlertRepository repository;

  final List<ScheduledAlert> _alerts = [];

  UnmodifiableListView<ScheduledAlert> get alerts =>
      UnmodifiableListView(_alerts);

  Future<void> load() async {
    final now = DateTime.now();
    _alerts
      ..clear()
      ..addAll(
        (await repository.load()).where((alert) {
          return alert.scheduledAt.isAfter(now);
        }),
      )
      ..sort(_sortByDate);
    await repository.save(_alerts);
    notifyListeners();
  }

  Future<void> schedule({
    required String title,
    required DateTime scheduledAt,
    required bool vibrationEnabled,
    required int vibrationBursts,
    required int vibrationDurationMs,
    required int pauseDurationMs,
    required bool toneEnabled,
  }) async {
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw ArgumentError.value(
        scheduledAt,
        'scheduledAt',
        'Choose a future date and time.',
      );
    }

    final alert = ScheduledAlert(
      id: _nextId(),
      title: title.trim().isEmpty ? 'Scheduled alert' : title.trim(),
      scheduledAt: scheduledAt,
      vibrationEnabled: vibrationEnabled,
      vibrationBursts: vibrationBursts,
      vibrationDurationMs: vibrationDurationMs,
      pauseDurationMs: pauseDurationMs,
      toneEnabled: toneEnabled,
    );

    await scheduler.schedule(alert);
    _alerts
      ..add(alert)
      ..sort(_sortByDate);
    await repository.save(_alerts);
    notifyListeners();
  }

  Future<void> cancel(ScheduledAlert alert) async {
    await scheduler.cancel(alert.id);
    _alerts.removeWhere((item) => item.id == alert.id);
    await repository.save(_alerts);
    notifyListeners();
  }

  int _nextId() {
    var id = DateTime.now().microsecondsSinceEpoch.remainder(0x7fffffff);
    final usedIds = _alerts.map((alert) => alert.id).toSet();
    while (usedIds.contains(id)) {
      id = (id + 1).remainder(0x7fffffff);
    }
    return id;
  }

  static int _sortByDate(ScheduledAlert a, ScheduledAlert b) {
    return a.scheduledAt.compareTo(b.scheduledAt);
  }
}

import 'dart:convert';

import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AlertRepository {
  Future<List<ScheduledAlert>> load();

  Future<void> save(List<ScheduledAlert> alerts);
}

class PreferencesAlertRepository implements AlertRepository {
  PreferencesAlertRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _storageKey = 'scheduled_alerts';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<ScheduledAlert>> load() async {
    final values = await _preferences.getStringList(_storageKey) ?? [];
    return values
        .map(
          (value) => ScheduledAlert.fromJson(
            jsonDecode(value) as Map<String, Object?>,
          ),
        )
        .toList();
  }

  @override
  Future<void> save(List<ScheduledAlert> alerts) {
    return _preferences.setStringList(
      _storageKey,
      alerts.map((alert) => jsonEncode(alert.toJson())).toList(),
    );
  }
}

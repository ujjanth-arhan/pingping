import 'package:pingping/features/alerts/domain/scheduled_alert.dart';

abstract interface class AlertScheduler {
  Future<void> schedule(ScheduledAlert alert);

  Future<void> cancel(int id);
}

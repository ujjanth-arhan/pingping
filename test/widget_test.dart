import 'package:flutter_test/flutter_test.dart';
import 'package:pingping/app.dart';
import 'package:pingping/core/theme/theme_controller.dart';
import 'package:pingping/features/alerts/data/alert_repository.dart';
import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';
import 'package:pingping/features/alerts/services/alert_scheduler.dart';

void main() {
  testWidgets('shows the empty scheduled alerts state', (tester) async {
    final controller = AlertController(
      scheduler: _FakeScheduler(),
      repository: _MemoryRepository(),
    );
    await controller.load();

    await tester.pumpWidget(
      PingpingApp(controller: controller, themeController: ThemeController()),
    );

    expect(find.text('Scheduled alerts'), findsOneWidget);
    expect(find.text('No alerts yet'), findsOneWidget);
    expect(find.text('Schedule alert'), findsOneWidget);
  });

  testWidgets('opens calendar destination', (tester) async {
    final controller = AlertController(
      scheduler: _FakeScheduler(),
      repository: _MemoryRepository(),
    );
    await controller.load();

    await tester.pumpWidget(
      PingpingApp(controller: controller, themeController: ThemeController()),
    );
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    expect(find.text('Calendar'), findsNWidgets(2));
  });

  test('scheduled alert serializes and deserializes', () {
    final alert = ScheduledAlert(
      id: 42,
      title: 'Stretch',
      scheduledAt: DateTime(2030, 1, 2, 10, 30),
      vibrationEnabled: true,
      vibrationBursts: 3,
      vibrationDurationMs: 500,
      pauseDurationMs: 300,
      toneEnabled: true,
    );

    final restored = ScheduledAlert.fromJson(alert.toJson());

    expect(restored.id, alert.id);
    expect(restored.title, alert.title);
    expect(restored.scheduledAt, alert.scheduledAt);
    expect(restored.vibrationBursts, alert.vibrationBursts);
    expect(restored.toneEnabled, isTrue);
  });
}

class _FakeScheduler implements AlertScheduler {
  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> schedule(ScheduledAlert alert) async {}
}

class _MemoryRepository implements AlertRepository {
  List<ScheduledAlert> values = [];

  @override
  Future<List<ScheduledAlert>> load() async => values;

  @override
  Future<void> save(List<ScheduledAlert> alerts) async {
    values = List.of(alerts);
  }
}

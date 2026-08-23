import 'package:flutter/material.dart';
import 'package:pingping/app.dart';
import 'package:pingping/core/theme/theme_controller.dart';
import 'package:pingping/features/alerts/data/alert_repository.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';
import 'package:pingping/features/alerts/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.initialize();

  final themeController = ThemeController();
  await themeController.load();

  final controller = AlertController(
    scheduler: notificationService,
    repository: PreferencesAlertRepository(),
  );
  await controller.load();

  runApp(PingpingApp(controller: controller, themeController: themeController));
}

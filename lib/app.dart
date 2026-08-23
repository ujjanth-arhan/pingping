import 'package:flutter/material.dart';
import 'package:pingping/core/theme/app_theme.dart';
import 'package:pingping/core/theme/theme_controller.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';
import 'package:pingping/features/alerts/presentation/home_screen.dart';

class PingpingApp extends StatelessWidget {
  const PingpingApp({
    super.key,
    required this.controller,
    required this.themeController,
  });

  final AlertController controller;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Pingping',
        theme: AppTheme.light(themeController.preset),
        darkTheme: AppTheme.dark(themeController.preset),
        themeMode: themeController.mode,
        home: HomeScreen(
          controller: controller,
          themeController: themeController,
        ),
      ),
    );
  }
}

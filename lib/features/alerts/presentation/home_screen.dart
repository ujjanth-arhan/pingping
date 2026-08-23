import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pingping/core/theme/app_theme.dart';
import 'package:pingping/core/theme/theme_controller.dart';
import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';
import 'package:pingping/features/alerts/presentation/calendar_screen.dart';
import 'package:pingping/features/alerts/presentation/widgets/schedule_alert_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.themeController,
  });

  final AlertController controller;
  final ThemeController themeController;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pingping'),
        actions: [
          IconButton(
            tooltip: 'Choose theme',
            onPressed: _showThemePicker,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: 'About scheduled alerts',
            onPressed: _showInfo,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _AlertsView(controller: widget.controller, onCancel: _cancel),
          CalendarScreen(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScheduler,
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Schedule alert'),
      ),
    );
  }

  Future<void> _openScheduler() async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ScheduleAlertSheet(controller: widget.controller),
    );
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _cancel(ScheduledAlert alert) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.controller.cancel(alert);
    } on Exception catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _showThemePicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _ThemePicker(controller: widget.themeController),
    );
  }

  void _showInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How alerts work'),
        content: Text(
          Platform.isIOS
              ? 'iOS schedules the notification and tone, but does not expose '
                    'custom vibration burst patterns to apps.'
              : 'Android schedules alerts locally. Exact timing depends on the '
                    'exact-alarm permission and the device battery settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _AlertsView extends StatelessWidget {
  const _AlertsView({required this.controller, required this.onCancel});

  final AlertController controller;
  final ValueChanged<ScheduledAlert> onCancel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: _Header(alertCount: controller.alerts.length),
                    ),
                  ),
                  if (controller.alerts.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                      sliver: SliverList.separated(
                        itemCount: controller.alerts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final alert = controller.alerts[index];
                          return _AlertCard(
                            alert: alert,
                            onCancel: () => onCancel(alert),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Appearance',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {controller.mode},
              onSelectionChanged: (selection) {
                controller.setMode(selection.first);
              },
            ),
            const SizedBox(height: 24),
            Text('Color theme', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ThemePreset.values.map((preset) {
                return ChoiceChip(
                  selected: controller.preset == preset,
                  onSelected: (_) => controller.setPreset(preset),
                  avatar: CircleAvatar(backgroundColor: preset.seedColor),
                  label: Text(preset.label),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.alertCount});

  final int alertCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scheduled alerts',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          alertCount == 1 ? '1 alert is ready' : '$alertCount alerts are ready',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 20),
          Text('No alerts yet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Schedule a notification with a tone and a vibration pattern.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.onCancel});

  final ScheduledAlert alert;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final date = alert.scheduledAt;
    final features = [
      if (alert.toneEnabled) 'Tone',
      if (alert.vibrationEnabled) '${alert.vibrationBursts} vibration bursts',
      if (!alert.toneEnabled && !alert.vibrationEnabled) 'Silent',
    ].join(' | ');

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(18, 10, 8, 10),
        leading: CircleAvatar(
          child: Icon(alert.toneEnabled ? Icons.volume_up : Icons.volume_off),
        ),
        title: Text(
          alert.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${_formatDateTime(date)}\n$features'),
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Cancel alert',
          onPressed: onCancel,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

String _formatDateTime(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final period = value.hour < 12 ? 'AM' : 'PM';
  return '${value.month}/${value.day}/${value.year} at $hour:$minute $period';
}

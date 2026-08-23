import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';

class ScheduleAlertSheet extends StatefulWidget {
  const ScheduleAlertSheet({super.key, required this.controller});

  final AlertController controller;

  @override
  State<ScheduleAlertSheet> createState() => _ScheduleAlertSheetState();
}

class _ScheduleAlertSheetState extends State<ScheduleAlertSheet> {
  final _titleController = TextEditingController();

  late DateTime _scheduledAt;
  bool _vibrationEnabled = true;
  bool _toneEnabled = true;
  double _bursts = 3;
  double _vibrationDuration = 500;
  double _pauseDuration = 300;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().add(const Duration(minutes: 5));
    _scheduledAt = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New alert',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Label',
                  hintText: 'Take a break',
                  prefixIcon: Icon(Icons.label_outline),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date',
                      value:
                          '${_scheduledAt.month}/${_scheduledAt.day}/${_scheduledAt.year}',
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.schedule,
                      label: 'Time',
                      value: TimeOfDay.fromDateTime(_scheduledAt)
                          .format(context),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _Section(
                title: 'Alert effects',
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.vibration),
                    title: const Text('Vibration'),
                    subtitle: Text(
                      Platform.isIOS
                          ? 'Uses the system vibration on iOS'
                          : 'Use a custom burst pattern',
                    ),
                    value: _vibrationEnabled,
                    onChanged: (value) {
                      setState(() => _vibrationEnabled = value);
                    },
                  ),
                  if (_vibrationEnabled && Platform.isAndroid) ...[
                    _LabeledSlider(
                      label: 'Bursts',
                      valueLabel: _bursts.round().toString(),
                      value: _bursts,
                      min: 1,
                      max: 8,
                      divisions: 7,
                      onChanged: (value) => setState(() => _bursts = value),
                    ),
                    _LabeledSlider(
                      label: 'Vibration length',
                      valueLabel: '${_vibrationDuration.round()} ms',
                      value: _vibrationDuration,
                      min: 100,
                      max: 1500,
                      divisions: 14,
                      onChanged: (value) {
                        setState(() => _vibrationDuration = value);
                      },
                    ),
                    _LabeledSlider(
                      label: 'Pause between bursts',
                      valueLabel: '${_pauseDuration.round()} ms',
                      value: _pauseDuration,
                      min: 100,
                      max: 1000,
                      divisions: 9,
                      onChanged: (value) {
                        setState(() => _pauseDuration = value);
                      },
                    ),
                  ],
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.music_note_outlined),
                    title: const Text('Tone'),
                    subtitle: const Text('Play the system notification tone'),
                    value: _toneEnabled,
                    onChanged: (value) {
                      setState(() => _toneEnabled = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _schedule,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.notifications_active_outlined),
                label: Text(_saving ? 'Scheduling...' : 'Schedule alert'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (value == null) return;
    setState(() {
      _scheduledAt = DateTime(
        value.year,
        value.month,
        value.day,
        _scheduledAt.hour,
        _scheduledAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );
    if (value == null) return;
    setState(() {
      _scheduledAt = DateTime(
        _scheduledAt.year,
        _scheduledAt.month,
        _scheduledAt.day,
        value.hour,
        value.minute,
      );
    });
  }

  Future<void> _schedule() async {
    setState(() => _saving = true);
    try {
      await widget.controller.schedule(
        title: _titleController.text,
        scheduledAt: _scheduledAt,
        vibrationEnabled: _vibrationEnabled,
        vibrationBursts: _bursts.round(),
        vibrationDurationMs: _vibrationDuration.round(),
        pauseDurationMs: _pauseDuration.round(),
        toneEnabled: _toneEnabled,
      );
      if (mounted) Navigator.pop(context);
    } on Exception catch (error) {
      if (mounted) Navigator.pop(context, error.toString());
    }
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelMedium),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text(valueLabel)],
          ),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

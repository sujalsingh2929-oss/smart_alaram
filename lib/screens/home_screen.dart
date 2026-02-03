import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_first_app/services/notification_service.dart';
import '../models/alarm_model.dart';
import 'add_alarm_screen.dart';
import 'stopwatch_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<Alarm> alarmBox;
  int? _hoveredIndex;

  String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    // Removed testSound() - was annoying on every app launch
    alarmBox = Hive.box<Alarm>('alarms');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Alarm'),
        actions: [
          IconButton(
            tooltip: 'Stopwatch',
            icon: const Icon(Icons.timer),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StopwatchScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Add alarm',
            icon: const Icon(Icons.add_alarm),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddAlarmScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final maxWidth = isWide ? 1040.0 : 720.0;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, isWide),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: alarmBox.listenable(),
                        builder: (context, Box<Alarm> box, _) {
                          if (box.isEmpty) {
                            return _buildEmptyState(theme);
                          }

                          if (isWide) {
                            return GridView.builder(
                              itemCount: box.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisExtent: 140,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemBuilder: (context, index) {
                                final alarm = box.getAt(index)!;
                                return _buildAlarmCard(context, alarm, index);
                              },
                            );
                          }

                          return ListView.separated(
                            itemCount: box.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final alarm = box.getAt(index)!;
                              return Dismissible(
  key: ValueKey(alarm.id),
  direction: DismissDirection.endToStart,
  background: Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    color: Colors.red,
    child: const Icon(Icons.delete, color: Colors.white),
  ),
  onDismissed: (_) async {
    await NotificationService.cancelAlarm(alarm.id);
    await alarm.delete();
  },
  child: _buildAlarmCard(context, alarm, index),
);

                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Alarm'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddAlarmScreen(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.alarm, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stay on time with smart alarms',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Plan around commute time and traffic conditions with a clean, focused workflow.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddAlarmScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create alarm'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.alarm_add, size: 44, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('No alarms yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Create your first smart alarm to see it here.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlarmCard(BuildContext context, Alarm alarm, int index) {
    final theme = Theme.of(context);
    final hovered = _hoveredIndex == index;
    final subtitle = alarm.isLocationBased
        ? _buildSmartSubtitle(alarm)
        : (alarm.label.isEmpty ? 'Alarm' : alarm.label);

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hovered
                ? theme.colorScheme.primary.withOpacity(0.35)
                : theme.colorScheme.outlineVariant,
          ),
          boxShadow: hovered
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: alarm.isLocationBased
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                alarm.isLocationBased ? Icons.navigation : Icons.alarm,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatTime(alarm.hour, alarm.minute),
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 10),
                      if (alarm.isLocationBased)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Smart commute',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch.adaptive(
              value: alarm.enabled,
              onChanged: (val) {
                alarm.enabled = val;
                alarm.save();
                
                // Cancel or reschedule notification
                if (!val) {
                  NotificationService.cancelAlarm(alarm.id);

                } else {
                  // Reschedule the alarm
                  final now = DateTime.now();
                  DateTime scheduled = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    alarm.hour,
                    alarm.minute,
                  );
                  if (scheduled.isBefore(now)) {
                    scheduled = scheduled.add(const Duration(days: 1));
                  }
                  final label = alarm.isLocationBased && alarm.destinationLabel.isNotEmpty
                      ? 'Commute to ${alarm.destinationLabel}'
                      : alarm.label;
                  NotificationService.scheduleAlarm(alarm);

                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _buildSmartSubtitle(Alarm alarm) {
    final destination = alarm.destinationLabel.isEmpty
        ? 'Destination'
        : alarm.destinationLabel;
    final arrival = _formatTime(alarm.arrivalHour, alarm.arrivalMinute);
    final travel = alarm.estimatedTravelMinutes;
    final traffic = alarm.trafficAware ? alarm.trafficDelayMinutes : 0;
    final buffer = alarm.bufferMinutes;
    final trafficText = alarm.trafficAware ? 'traffic ${traffic}m' : 'traffic off';

    return '$destination • Arrive $arrival • ${travel}m + $trafficText + buffer ${buffer}m';
  }
}

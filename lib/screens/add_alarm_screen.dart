import 'package:flutter/material.dart';
import '../models/alarm_model.dart';
import '../services/notification_service.dart';
import '../services/location_service.dart';
import 'package:hive/hive.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'location_picker_screen.dart';

class AddAlarmScreen extends StatefulWidget {
  const AddAlarmScreen({super.key});

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  TimeOfDay _time = TimeOfDay.now();
  bool _isLocationBased = false;
  bool _trafficAware = true;
  LatLng? _destinationCoordinates;

  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _travelMinutesController = TextEditingController(text: '30');
  final TextEditingController _trafficMinutesController = TextEditingController(text: '10');
  final TextEditingController _bufferMinutesController = TextEditingController(text: '5');

  @override
  void dispose() {
    _labelController.dispose();
    _destinationController.dispose();
    _travelMinutesController.dispose();
    _trafficMinutesController.dispose();
    _bufferMinutesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  int _parseMinutes(TextEditingController controller) {
    final val = int.tryParse(controller.text.trim());
    return val == null || val < 0 ? 0 : val;
  }

  TimeOfDay _computeWakeTime() {
    if (!_isLocationBased) {
      return _time;
    }

    final travel = _parseMinutes(_travelMinutesController);
    final traffic = _trafficAware ? _parseMinutes(_trafficMinutesController) : 0;
    final buffer = _parseMinutes(_bufferMinutesController);
    final total = travel + traffic + buffer;

    final arrivalMinutes = (_time.hour * 60) + _time.minute;
    var wakeMinutes = arrivalMinutes - total;
    if (wakeMinutes < 0) {
      wakeMinutes += 24 * 60;
    }

    final wakeHour = (wakeMinutes ~/ 60) % 24;
    final wakeMinute = wakeMinutes % 60;
    return TimeOfDay(hour: wakeHour, minute: wakeMinute);
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLocation: _destinationCoordinates,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _destinationCoordinates = result;
      });

      // Auto-calculate travel time from current location
      final currentPosition = await LocationService.getCurrentLocation();
      if (currentPosition != null) {
        final from = LatLng(currentPosition.latitude, currentPosition.longitude);
        final travelTime = LocationService.calculateTravelTimeMinutes(from, result);
        final trafficTime = (travelTime * 0.3).ceil(); // 30% traffic delay estimate
        
        _travelMinutesController.text = travelTime.toString();
        _trafficMinutesController.text = trafficTime.toString();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Alarm')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final maxWidth = isWide ? 900.0 : 720.0;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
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
                            child: Icon(Icons.edit_calendar, color: theme.colorScheme.primary),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Create a new alarm',
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Set a time or build a commute-aware alarm that adapts to traffic.',
                                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Alarm basics',
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _pickTime,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: theme.colorScheme.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.access_time, color: theme.colorScheme.primary),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _time.format(context),
                                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _isLocationBased ? 'Arrival time' : 'Wake time',
                                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_right),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _labelController,
                              decoration: const InputDecoration(
                                labelText: 'Label (optional)',
                                prefixIcon: Icon(Icons.title),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Location-based alarm'),
                              subtitle: const Text('Adjust wake time based on your commute'),
                              value: _isLocationBased,
                              onChanged: (val) => setState(() => _isLocationBased = val),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_isLocationBased) ...[
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Commute settings',
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _destinationController,
                                      decoration: const InputDecoration(
                                        labelText: 'Destination',
                                        prefixIcon: Icon(Icons.place),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    onPressed: _pickLocation,
                                    icon: const Icon(Icons.map),
                                    label: const Text('Pick'),
                                  ),
                                ],
                              ),
                              if (_destinationCoordinates != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: theme.colorScheme.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Location selected: ${_destinationCoordinates!.latitude.toStringAsFixed(4)}, ${_destinationCoordinates!.longitude.toStringAsFixed(4)}',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              LayoutBuilder(
                                builder: (context, inner) {
                                  final width = inner.maxWidth;
                                  final fieldWidth = width >= 720
                                      ? (width - 24) / 3
                                      : width >= 520
                                          ? (width - 12) / 2
                                          : width;

                                  return Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: [
                                      SizedBox(
                                        width: fieldWidth,
                                        child: TextField(
                                          controller: _travelMinutesController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'Travel (min)',
                                          ),
                                          onChanged: (_) => setState(() {}),
                                        ),
                                      ),
                                      SizedBox(
                                        width: fieldWidth,
                                        child: TextField(
                                          controller: _trafficMinutesController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'Traffic delay (min)',
                                          ),
                                          onChanged: (_) => setState(() {}),
                                        ),
                                      ),
                                      SizedBox(
                                        width: fieldWidth,
                                        child: TextField(
                                          controller: _bufferMinutesController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'Buffer (min)',
                                          ),
                                          onChanged: (_) => setState(() {}),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Traffic-aware adjustment'),
                                subtitle: const Text('Include live traffic delay in wake time'),
                                value: _trafficAware,
                                onChanged: (val) => setState(() => _trafficAware = val),
                              ),
                              const SizedBox(height: 8),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.auto_graph),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Suggested wake time: ${_formatTime(_computeWakeTime())}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Save Alarm'),
                        onPressed: () async  {
                          final wakeTime = _computeWakeTime();
                          final travel = _parseMinutes(_travelMinutesController);
                          final traffic = _trafficAware ? _parseMinutes(_trafficMinutesController) : 0;
                          final buffer = _parseMinutes(_bufferMinutesController);

                          final alarm = Alarm(
                            id: DateTime.now().millisecondsSinceEpoch % 100000,
                            hour: wakeTime.hour,
                            minute: wakeTime.minute,
                            label: _labelController.text,
                            enabled: true,
                            isLocationBased: _isLocationBased,
                            repeatDays: [],
                            destinationLabel: _destinationController.text.trim(),
                            arrivalHour: _time.hour,
                            arrivalMinute: _time.minute,
                            estimatedTravelMinutes: travel,
                            trafficDelayMinutes: traffic,
                            bufferMinutes: buffer,
                            trafficAware: _trafficAware,
                            destinationLatitude: _destinationCoordinates?.latitude,
                            destinationLongitude: _destinationCoordinates?.longitude,
                          );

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

                          final rawLabel = _isLocationBased && _destinationController.text.trim().isNotEmpty
    ? 'Commute to ${_destinationController.text.trim()}'
    : alarm.label;

final label = rawLabel.trim().isNotEmpty ? rawLabel : 'Alarm';



                          await NotificationService.scheduleAlarm(alarm);


                          Hive.box<Alarm>('alarms').add(alarm);
                          Navigator.pop(context,alarm);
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
    );
  }
} 
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AlarmRingScreen extends StatefulWidget {
  final String label;

  const AlarmRingScreen({super.key, required this.label});

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _playSound();
  }

  Future<void> _playSound() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('alarm.mp3'));
  }

  void _stopAlarm() async {
    await _player.stop();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.alarm, size: 100, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              widget.label.isEmpty ? 'Alarm Ringing' : widget.label,
              style: const TextStyle(color: Colors.white, fontSize: 26),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: _stopAlarm,
              child: const Text('STOP'),
            ),
          ],
        ),
      ),
    );
  }
}

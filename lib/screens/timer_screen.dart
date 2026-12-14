import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const _focusSeconds = 25 * 60;
  static const _breakSeconds = 5 * 60;

  bool _isFocus = true;
  bool _running = false;
  int _remaining = _focusSeconds;
  int _subjectIndex = 0;
  Timer? _timer;

  int get _total => _isFocus ? _focusSeconds : _breakSeconds;

  String get _timeText {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _finish();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _finish() {
    _timer?.cancel();
    if (_isFocus) appState.addStudyHours(25 / 60);
    setState(() {
      _running = false;
      _isFocus = !_isFocus;
      _remaining = _total;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = _total;
    });
  }

  void _switchMode(bool focus) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _isFocus = focus;
      _remaining = _total;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subject = appState.subjects[_subjectIndex];
    final color = _isFocus ? subject.color : const Color(0xFF2EAD6D);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Focus Timer',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Focus 25')),
              ButtonSegment(value: false, label: Text('Break 5')),
            ],
            selected: {_isFocus},
            onSelectionChanged: (s) => _switchMode(s.first),
          ),
          const SizedBox(height: 30),
          _TimerDial(
            timeText: _timeText,
            progress: _remaining / _total,
            isFocus: _isFocus,
            color: color,
          ),
          const SizedBox(height: 30),
          DropdownButtonFormField<int>(
            initialValue: _subjectIndex,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subject'),
            items: [
              for (int i = 0; i < appState.subjects.length; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(
                    appState.subjects[i].name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _running
                ? null
                : (v) => setState(() => _subjectIndex = v!),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.outlined(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                iconSize: 28,
              ),
              const SizedBox(width: 20),
              FilledButton.icon(
                onPressed: _toggle,
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 16,
                  ),
                ),
                icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                label: Text(
                  _running ? 'Pause' : 'Start',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimerDial extends StatelessWidget {
  final String timeText;
  final double progress;
  final bool isFocus;
  final Color color;

  const _TimerDial({
    required this.timeText,
    required this.progress,
    required this.isFocus,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 240,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 240,
              height: 240,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                backgroundColor: color.withAlpha(35),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeText,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isFocus ? 'Stay focused' : 'Take a break',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

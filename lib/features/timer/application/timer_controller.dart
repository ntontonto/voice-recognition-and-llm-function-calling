import 'dart:async';

import 'package:flutter/foundation.dart';

class TimerController extends ChangeNotifier {
  Timer? _ticker;
  DateTime? _endAt;
  Duration _remaining = Duration.zero;
  String _lastEvent = 'No timer event yet.';

  bool get isRunning => _ticker != null;

  String get lastEvent => _lastEvent;

  String get formattedRemaining {
    final int totalSeconds = _remaining.inSeconds;
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final String hh = hours.toString().padLeft(2, '0');
      return '$hh:$mm:$ss';
    }
    return '$mm:$ss';
  }

  void start(int durationSeconds, {String? label}) {
    _ticker?.cancel();
    _remaining = Duration(seconds: durationSeconds);
    _endAt = DateTime.now().add(_remaining);
    _lastEvent = label == null
        ? 'Started timer for ${durationSeconds}s.'
        : 'Started "$label" timer for ${durationSeconds}s.';
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void reportStatus() {
    _lastEvent = isRunning
        ? 'Status requested while timer is running.'
        : 'Status requested while timer is idle.';
    notifyListeners();
  }

  void rejectInvalidDuration() {
    _lastEvent = 'Rejected invalid timer duration.';
    notifyListeners();
  }

  void _tick() {
    if (_endAt == null) {
      return;
    }

    final Duration nextRemaining = _endAt!.difference(DateTime.now());
    if (nextRemaining <= Duration.zero) {
      _ticker?.cancel();
      _ticker = null;
      _endAt = null;
      _remaining = Duration.zero;
      _lastEvent = 'Timer completed.';
      notifyListeners();
      return;
    }

    _remaining = nextRemaining;
    notifyListeners();
  }

  void stop(String reason) {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _remaining = Duration.zero;
    _lastEvent = reason;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

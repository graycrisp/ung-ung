import 'dart:async';

/// Drift-corrected BPM sequencer clock.
///
/// Uses a Stopwatch as absolute time reference and calculates each tick's
/// deadline as `tickCount * stepMicros`. This bounds drift to a single
/// callback's jitter (~1-2ms on macOS) rather than letting it accumulate.
class SequencerTimer {
  int _bpm;
  final void Function(int step) onTick;

  int _currentStep = 0;
  Timer? _timer;
  final Stopwatch _clock = Stopwatch();
  int _tickCount = 0;
  bool _running = false;

  SequencerTimer({required int bpm, required this.onTick}) : _bpm = bpm;

  /// Microseconds per 16th note at current BPM.
  /// At 128 BPM: (60,000,000 / 128) / 4 = 117,187 µs ≈ 117.2 ms
  int get _stepMicros => (60000000 ~/ _bpm) ~/ 4;

  bool get isRunning => _running;

  void start() {
    _running = true;
    _tickCount = 0;
    _currentStep = 0;
    _clock
      ..reset()
      ..start();
    _scheduleNext();
  }

  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _clock
      ..stop()
      ..reset();
  }

  void updateBpm(int newBpm) {
    _bpm = newBpm.clamp(60, 200);
    // The next scheduled tick will use the corrected interval automatically.
  }

  void _scheduleNext() {
    if (!_running) return;

    _tickCount++;
    final int targetMicros = _tickCount * _stepMicros;
    final int nowMicros = _clock.elapsedMicroseconds;
    final int delayMicros = targetMicros - nowMicros;

    _timer?.cancel();
    _timer = Timer(
      Duration(microseconds: delayMicros > 0 ? delayMicros : 0),
      () {
        if (!_running) return;
        onTick(_currentStep);
        _currentStep = (_currentStep + 1) % 16;
        _scheduleNext();
      },
    );
  }
}

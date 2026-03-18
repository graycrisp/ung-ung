import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/track_type.dart';
import '../services/audio_engine.dart';
import '../services/sequencer_timer.dart';
import '../services/recording_service.dart';

enum RecordingState { idle, armed, recording, exporting }

class SequencerModel extends ChangeNotifier {
  static const int steps = 16;
  static const int defaultBpm = 128;

  // 4 tracks × 16 steps: true = step is active
  final Map<TrackType, List<bool>> grid = {
    TrackType.kick: [
      true, false, false, false, true, false, false, false,
      true, false, false, false, true, false, false, false
    ],
    TrackType.hihat: [
      false, false, true, false, false, false, true, false,
      false, false, true, false, false, false, true, false
    ],
    TrackType.clap: [
      false, false, false, false, true, false, false, false,
      false, false, false, false, true, false, false, false
    ],
    TrackType.synth: [
      false, true, false, false, false, false, true, false,
      false, true, false, false, false, false, false, true
    ],
  };

  int _currentStep = 0;
  int _bpm = defaultBpm;
  bool _isPlaying = false;
  bool _dropEngaged = false;

  // XY Pad state
  double filterX = 0.85;
  double filterY = 0.05;

  // Recording state
  RecordingState _recordingState = RecordingState.idle;
  int recordBars = 2;
  int _recordingBar = 0;
  int _recordingStepCount = 0;

  late AudioEngine _audioEngine;
  late SequencerTimer _timer;
  late RecordingService _recordingService;
  bool _initialized = false;

  // ── Getters ──────────────────────────────────────────────────────────────

  bool get isPlaying => _isPlaying;
  int get currentStep => _currentStep;
  int get bpm => _bpm;
  bool get dropEngaged => _dropEngaged;
  bool get initialized => _initialized;
  RecordingState get recordingState => _recordingState;
  int get recordingBar => _recordingBar;

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<void> initialize(
    AudioEngine engine,
    RecordingService recordingService,
    AssetBundle bundle,
  ) async {
    _audioEngine = engine;
    _recordingService = recordingService;
    _timer = SequencerTimer(bpm: _bpm, onTick: _onTick);
    await _audioEngine.initialize();
    // Load samples for recording in background (non-blocking)
    recordingService.initialize(bundle);
    _initialized = true;
    notifyListeners();
  }

  // ── Transport ─────────────────────────────────────────────────────────────

  void play() {
    if (_isPlaying || !_initialized) return;
    _isPlaying = true;
    _currentStep = 0;
    // Auto-start recording if armed
    if (_recordingState == RecordingState.armed) {
      _recordingState = RecordingState.recording;
      _recordingBar = 0;
      _recordingStepCount = 0;
    }
    _timer.start();
    notifyListeners();
  }

  void stop() {
    _isPlaying = false;
    _currentStep = 0;
    _timer.stop();
    // Cancel recording if it was in progress
    if (_recordingState == RecordingState.recording) {
      _recordingState = RecordingState.idle;
      _recordingBar = 0;
      _recordingStepCount = 0;
    }
    notifyListeners();
  }

  void togglePlayStop() => _isPlaying ? stop() : play();

  void setBpm(int newBpm) {
    _bpm = newBpm.clamp(60, 200);
    _timer.updateBpm(_bpm);
    notifyListeners();
  }

  // ── Grid ─────────────────────────────────────────────────────────────────

  void toggleStep(TrackType track, int step) {
    grid[track]![step] = !grid[track]![step];
    notifyListeners();
  }

  void chaos() {
    final rng = Random();
    for (int i = 0; i < steps; i++) {
      grid[TrackType.kick]![i] = (i % 4 == 0) || rng.nextDouble() < 0.25;
    }
    for (int i = 0; i < steps; i++) {
      grid[TrackType.hihat]![i] = (i % 2 == 0) || rng.nextDouble() < 0.3;
    }
    for (int i = 0; i < steps; i++) {
      grid[TrackType.clap]![i] = (i == 4 || i == 12) || rng.nextDouble() < 0.15;
    }
    for (int i = 0; i < steps; i++) {
      grid[TrackType.synth]![i] = rng.nextDouble() < 0.28;
    }
    notifyListeners();
  }

  void clearAll() {
    for (final track in TrackType.values) {
      for (int i = 0; i < steps; i++) {
        grid[track]![i] = false;
      }
    }
    notifyListeners();
  }

  // ── XY Pad ────────────────────────────────────────────────────────────────

  void updateFilterAudio(double x, double y) {
    filterX = x;
    filterY = y;
    _audioEngine.updateFilter(x, y);
  }

  // ── Drop ─────────────────────────────────────────────────────────────────

  void engageDrop() {
    _dropEngaged = true;
    _audioEngine.engageDrop();
    notifyListeners();
  }

  void releaseDrop() {
    _dropEngaged = false;
    _audioEngine.releaseDrop(filterX, filterY);
    notifyListeners();
  }

  // ── Track volumes ─────────────────────────────────────────────────────────

  void setTrackVolume(TrackType track, double volume) {
    _audioEngine.setTrackVolume(track, volume);
  }

  double getTrackVolume(TrackType track) => _audioEngine.getTrackVolume(track);

  // ── Recording ─────────────────────────────────────────────────────────────

  void armRecording() {
    if (_recordingState == RecordingState.idle) {
      _recordingState = RecordingState.armed;
      notifyListeners();
    }
  }

  void disarmRecording() {
    if (_recordingState == RecordingState.armed) {
      _recordingState = RecordingState.idle;
      notifyListeners();
    }
  }

  void stopAndExportRecording() {
    if (_recordingState == RecordingState.recording) {
      _triggerExport();
    }
  }

  Future<void> _triggerExport() async {
    _recordingState = RecordingState.exporting;
    notifyListeners();

    // Snapshot the grid at time of export
    final gridSnapshot = {
      for (final track in TrackType.values)
        track: List<bool>.from(grid[track]!)
    };
    final trackVolumes = {
      for (final track in TrackType.values)
        track: _audioEngine.getTrackVolume(track)
    };

    await _recordingService.export(
      grid: gridSnapshot,
      bpm: _bpm,
      bars: recordBars,
      trackVolumes: trackVolumes,
    );

    _recordingState = RecordingState.idle;
    _recordingBar = 0;
    _recordingStepCount = 0;
    notifyListeners();
  }

  // ── Internal ──────────────────────────────────────────────────────────────

  void _onTick(int step) {
    _currentStep = step;
    for (final track in TrackType.values) {
      if (grid[track]![step]) {
        _audioEngine.triggerTrack(track);
      }
    }

    // Track recording bar progress
    if (_recordingState == RecordingState.recording) {
      _recordingStepCount++;
      _recordingBar = _recordingStepCount ~/ 16;
      if (_recordingStepCount >= 16 * recordBars) {
        // Auto-stop playback and export
        _isPlaying = false;
        _timer.stop();
        _triggerExport();
      }
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer.stop();
    _audioEngine.dispose();
    super.dispose();
  }
}

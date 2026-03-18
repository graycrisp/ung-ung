import 'dart:math' as math;
import 'package:flutter_soloud/flutter_soloud.dart';
import '../models/track_type.dart';

/// Central audio engine. Wraps flutter_soloud.
/// Handles sample loading, BiQuad filter, and the drop effect.
class AudioEngine {
  final _soloud = SoLoud.instance;

  final Map<TrackType, AudioSource> _sources = {};

  // Track volumes (0.0-1.0)
  final Map<TrackType, double> _trackVolumes = {
    for (final t in TrackType.values) t: t.defaultVolume,
  };

  double _masterVolume = 0.88;
  bool _dropEngaged = false;

  bool get isInitialized => _soloud.isInitialized;

  Future<void> initialize() async {
    await _soloud.init();

    // Load all samples into memory for fast retriggering
    for (final track in TrackType.values) {
      _sources[track] = await _soloud.loadAsset('assets/${track.assetPath}');
    }

    // Activate global BiQuad resonant low-pass filter for XY pad acid effect
    _soloud.filters.biquadResonantFilter.activate();
    _soloud.filters.biquadResonantFilter.wet.value = 1.0;
    _soloud.filters.biquadResonantFilter.frequency.value = 15000.0; // wide open
    _soloud.filters.biquadResonantFilter.resonance.value = 0.1;
  }

  /// Fire a sample for one sequencer step.
  Future<void> triggerTrack(TrackType track, {double velocity = 1.0}) async {
    final source = _sources[track];
    if (source == null) return;

    final trackVol = _trackVolumes[track]! * velocity * _masterVolume;
    final effectiveVol = _dropEngaged ? 0.0 : trackVol;

    await _soloud.play(source, volume: effectiveVol);
  }

  /// XY Pad update — logarithmic frequency mapping for musical response.
  /// x: 0.0–1.0 → frequency 80Hz–16000Hz (log scale)
  /// y: 0.0–1.0 → resonance 0.1–18.0 (linear)
  void updateFilter(double x, double y) {
    const double minHz = 80.0;
    const double maxHz = 16000.0;
    final double freq = minHz * math.pow(maxHz / minHz, x);
    final double res = 0.1 + (y * 17.9);

    _soloud.filters.biquadResonantFilter.frequency.value = freq.clamp(80.0, 16000.0);
    _soloud.filters.biquadResonantFilter.resonance.value = res.clamp(0.1, 18.0);
  }

  /// Hold: cut bass/synth immediately.
  void engageDrop() {
    _dropEngaged = true;
    // Also sweep filter closed for dramatic muffling
    _soloud.filters.biquadResonantFilter.frequency.value = 200.0;
    _soloud.filters.biquadResonantFilter.resonance.value = 3.0;
  }

  /// Release: THE DROP — all comes back with a resonance spike.
  void releaseDrop(double xyX, double xyY) {
    _dropEngaged = false;

    // Resonance spike
    _soloud.filters.biquadResonantFilter.resonance.value = 18.0;

    // Sweep filter back to wherever the XY pad was set
    const double minHz = 80.0;
    const double maxHz = 16000.0;
    final double targetFreq = minHz * math.pow(maxHz / minHz, xyX);
    final double targetRes = 0.1 + (xyY * 17.9);

    _soloud.filters.biquadResonantFilter.frequency
        .fadeFilterParameter(to: targetFreq.clamp(80.0, 16000.0), time: const Duration(milliseconds: 600));
    _soloud.filters.biquadResonantFilter.resonance
        .fadeFilterParameter(to: targetRes.clamp(0.1, 18.0), time: const Duration(milliseconds: 800));
  }

  void setTrackVolume(TrackType track, double volume) {
    _trackVolumes[track] = volume.clamp(0.0, 1.0);
  }

  void setMasterVolume(double volume) {
    _masterVolume = volume.clamp(0.0, 1.0);
  }

  double getTrackVolume(TrackType track) => _trackVolumes[track] ?? 1.0;
  double get masterVolume => _masterVolume;

  void dispose() {
    if (_soloud.isInitialized) {
      _soloud.filters.biquadResonantFilter.deactivate();
      _soloud.deinit();
    }
  }
}

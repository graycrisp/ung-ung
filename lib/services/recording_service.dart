import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:wav/wav.dart';
import '../models/track_type.dart';

/// Renders the current pattern to a WAV file by mixing sample buffers offline.
/// No real-time audio capture required — deterministic and CPU-side.
class RecordingService {
  static const int _sampleRate = 44100;

  // Decoded PCM channels per track: [left, right] or [mono]
  final Map<TrackType, Wav> _samples = {};

  bool get isReady => _samples.length == TrackType.values.length;

  Future<void> initialize(AssetBundle bundle) async {
    for (final track in TrackType.values) {
      final byteData = await bundle.load('assets/${track.assetPath}');
      final bytes = byteData.buffer.asUint8List();
      _samples[track] = Wav.read(bytes);
    }
  }

  /// Mix the pattern grid to a stereo WAV and prompt a save dialog.
  /// Returns the saved path, or null if cancelled or failed.
  Future<String?> export({
    required Map<TrackType, List<bool>> grid,
    required int bpm,
    required int bars,
    required Map<TrackType, double> trackVolumes,
  }) async {
    if (!isReady) return null;

    // Samples per 16th note step at the given BPM
    final stepSamples = (_sampleRate * 60.0 / (bpm * 4)).round();
    final totalSteps = 16 * bars;

    // Find longest sample to pad the output buffer
    int maxSampleLength = 0;
    for (final wav in _samples.values) {
      if (wav.channels.isNotEmpty) {
        maxSampleLength = max(maxSampleLength, wav.channels[0].length);
      }
    }

    final totalLength = totalSteps * stepSamples + maxSampleLength;
    final outputLeft = Float64List(totalLength);
    final outputRight = Float64List(totalLength);

    // Mix each active step into the output buffer
    for (int bar = 0; bar < bars; bar++) {
      for (int step = 0; step < 16; step++) {
        for (final track in TrackType.values) {
          if (grid[track]?[step] != true) continue;

          final wav = _samples[track]!;
          final volume = trackVolumes[track] ?? track.defaultVolume;
          final offsetSample = (bar * 16 + step) * stepSamples;

          // Get left and right channels (fall back to mono if needed)
          final srcLeft = wav.channels.isNotEmpty ? wav.channels[0] : Float64List(0);
          final srcRight = wav.channels.length > 1 ? wav.channels[1] : srcLeft;

          final end = min(srcLeft.length, totalLength - offsetSample);
          for (int s = 0; s < end; s++) {
            outputLeft[offsetSample + s] += srcLeft[s] * volume;
            outputRight[offsetSample + s] += srcRight[s] * volume;
          }
        }
      }
    }

    // Normalize to prevent clipping
    double peak = 0;
    for (int i = 0; i < totalLength; i++) {
      peak = max(peak, outputLeft[i].abs());
      peak = max(peak, outputRight[i].abs());
    }
    if (peak > 1.0) {
      for (int i = 0; i < totalLength; i++) {
        outputLeft[i] /= peak;
        outputRight[i] /= peak;
      }
    }

    // Save dialog
    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: 'Export Mix',
      fileName: 'ung-ung-${bpm}bpm.wav',
      allowedExtensions: ['wav'],
      type: FileType.custom,
    );
    if (savePath == null) return null;

    final output = Wav(
      [outputLeft, outputRight],
      _sampleRate,
      WavFormat.pcm16bit,
    );
    await output.writeFile(savePath);
    return savePath;
  }
}

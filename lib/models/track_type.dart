import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum TrackType {
  kick,
  hihat,
  clap,
  synth;

  String get label => switch (this) {
        TrackType.kick => 'KICK',
        TrackType.hihat => 'HIHAT',
        TrackType.clap => 'CLAP',
        TrackType.synth => 'SYNTH',
      };

  Color get color => switch (this) {
        TrackType.kick => AppColors.kickColor,
        TrackType.hihat => AppColors.hihatColor,
        TrackType.clap => AppColors.clapColor,
        TrackType.synth => AppColors.synthColor,
      };

  String get assetPath => switch (this) {
        TrackType.kick => 'sounds/kick.wav',
        TrackType.hihat => 'sounds/hihat.wav',
        TrackType.clap => 'sounds/clap.wav',
        TrackType.synth => 'sounds/synth.wav',
      };

  double get defaultVolume => switch (this) {
        TrackType.kick => 1.0,
        TrackType.hihat => 0.7,
        TrackType.clap => 0.75,
        TrackType.synth => 0.65,
      };
}

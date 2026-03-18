import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sequencer_model.dart';
import 'services/audio_engine.dart';
import 'services/recording_service.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

class UngUngApp extends StatelessWidget {
  final AudioEngine audioEngine;

  const UngUngApp({super.key, required this.audioEngine});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AudioEngine>.value(value: audioEngine),
        ChangeNotifierProvider<SequencerModel>(
          create: (ctx) {
            final model = SequencerModel();
            final recordingService = RecordingService();
            model.initialize(
              ctx.read<AudioEngine>(),
              recordingService,
              DefaultAssetBundle.of(ctx),
            );
            return model;
          },
        ),
      ],
      child: MaterialApp(
        title: 'ung-ung 웅웅',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const MainScreen(),
      ),
    );
  }
}

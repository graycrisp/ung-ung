import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'app.dart';
import 'services/audio_engine.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure the desktop window
  await windowManager.ensureInitialized();
  const windowOptions = WindowOptions(
    size: Size(1200, 720),
    minimumSize: Size(1000, 620),
    center: true,
    backgroundColor: Color(0xFF0D0D1A),
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden, // full-bleed cyberpunk look
    title: 'ung-ung 웅웅',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Boot audio engine before UI renders
  final audioEngine = AudioEngine();

  runApp(UngUngApp(audioEngine: audioEngine));
}

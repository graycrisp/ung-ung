# ung-ung (웅웅) — Setup Guide

## 1. Install Flutter

```bash
# Option A: Via Homebrew (recommended)
brew install --cask flutter

# Option B: Manual download
# https://docs.flutter.dev/get-started/install/macos/desktop

# Verify installation
flutter --version
flutter doctor
```

## 2. Enable macOS desktop support

```bash
flutter config --enable-macos-desktop
```

## 3. Set up the project

```bash
cd ~/Desktop/ung_ung

# Bootstrap Flutter project files (run from ung_ung directory)
flutter create . --platforms=macos

# Install dependencies
flutter pub get
```

## 4. Sound assets (already generated!)

The WAV files have already been generated. If you want to regenerate:

```bash
# (only if you want fresh variations)
python3 scripts/generate_sounds.py
```

## 5. Run the app

```bash
flutter run -d macos
```

---

## Troubleshooting

**"Audio engine failed to init"** — Ensure macOS audio permissions are granted in System Settings > Privacy & Security > Microphone (even for playback, SoLoud may need this on some macOS versions).

**"Assets not found"** — Run `flutter pub get` after any pubspec.yaml change.

**Window doesn't show** — Try `flutter clean && flutter run -d macos`.

## Controls

| Control | Action |
|---------|--------|
| Step buttons | Toggle steps on/off |
| ⚡ CHAOS | Randomize pattern |
| ▶ PLAY | Start/stop sequencer |
| XY Pad | X = filter cutoff, Y = resonance |
| DROP button | Hold to mute bass, release to BOOM! |
| BPM ▲▼ | Adjust tempo (long-press for ±5) |

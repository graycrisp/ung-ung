import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/neumorphic_style.dart';

class HeaderBar extends StatelessWidget {
  const HeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.warmMid.withOpacity(0.4),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _Logo(),
          const Spacer(),
          // OP-1 style screen display (center)
          _ScreenDisplay(),
          const Spacer(),
          // BPM control
          _BpmControl(),
          const SizedBox(width: 16),
          // Transport + REC
          _TransportButtons(),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '웅웅',
          style: TextStyle(
            color: AppColors.neonCyan,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            shadows: [
              Shadow(
                color: AppColors.neonCyan.withOpacity(0.6),
                blurRadius: 12,
              ),
              // Chromatic aberration — Gen Z synthwave effect
              Shadow(
                color: AppColors.neonPink.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(2, 0),
              ),
            ],
          ),
        ),
        Text(
          'UNG-UNG v1.0',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 8,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}

class _ScreenDisplay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, (int, bool, int)>(
      selector: (_, m) => (m.currentStep, m.isPlaying, m.bpm),
      builder: (context, data, _) {
        final (step, playing, bpm) = data;
        final stepStr = (step + 1).toString().padLeft(2, '0');
        final statusStr = playing ? 'PLAYING' : 'STOPPED';

        return Container(
          width: 300,
          decoration: NeumorphicStyle.screenPanel(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Step pulse dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(16, (i) {
                  final isActive = playing && i == step;
                  final isBeat = i % 4 == 0;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 40),
                    width: isBeat ? 8 : 5,
                    height: isBeat ? 8 : 5,
                    margin: EdgeInsets.symmetric(horizontal: isBeat ? 2 : 1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? AppColors.neonPink
                          : isBeat
                              ? AppColors.neonGreen.withOpacity(0.35)
                              : AppColors.neonGreen.withOpacity(0.15),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: AppColors.neonPink.withOpacity(0.8),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : null,
                    ),
                  );
                }),
              ),
              // LCD readout
              Text(
                'STEP $stepStr/16   $bpm BPM   $statusStr',
                style: const TextStyle(
                  color: AppColors.neonGreen,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontFamily: 'Courier New',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BpmControl extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, int>(
      selector: (_, m) => m.bpm,
      builder: (context, bpm, _) {
        final model = context.read<SequencerModel>();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: NeumorphicStyle.insetPanel(radius: 8),
          child: Row(
            children: [
              Text(
                'BPM',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$bpm',
                style: const TextStyle(
                  color: AppColors.neonCyan,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _BpmArrow(
                    icon: Icons.arrow_drop_up,
                    onTap: () => model.setBpm(bpm + 1),
                    onLongPress: () => model.setBpm(bpm + 5),
                  ),
                  _BpmArrow(
                    icon: Icons.arrow_drop_down,
                    onTap: () => model.setBpm(bpm - 1),
                    onLongPress: () => model.setBpm(bpm - 5),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BpmArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _BpmArrow({
    required this.icon,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Icon(icon, color: AppColors.neonCyan, size: 18),
    );
  }
}

class _TransportButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, (bool, bool, RecordingState)>(
      selector: (_, m) => (m.isPlaying, m.initialized, m.recordingState),
      builder: (context, data, _) {
        final (playing, initialized, recState) = data;
        final model = context.read<SequencerModel>();

        return Row(
          children: [
            _TransportBtn(
              label: playing ? '■  STOP' : '▶  PLAY',
              color: playing ? AppColors.neonPink : AppColors.neonGreen,
              active: playing,
              onTap: initialized ? model.togglePlayStop : null,
            ),
            const SizedBox(width: 10),
            _RecButton(state: recState, model: model),
          ],
        );
      },
    );
  }
}

class _TransportBtn extends StatefulWidget {
  final String label;
  final Color color;
  final bool active;
  final VoidCallback? onTap;

  const _TransportBtn({
    required this.label,
    required this.color,
    required this.active,
    this.onTap,
  });

  @override
  State<_TransportBtn> createState() => _TransportBtnState();
}

class _TransportBtnState extends State<_TransportBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: NeumorphicStyle.glowButton(widget.color,
            active: widget.active || _pressed),
        child: Text(
          widget.label,
          style: TextStyle(
            color: widget.color,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _RecButton extends StatefulWidget {
  final RecordingState state;
  final SequencerModel model;

  const _RecButton({required this.state, required this.model});

  @override
  State<_RecButton> createState() => _RecButtonState();
}

class _RecButtonState extends State<_RecButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  Timer? _blinkTimer;
  bool _blinkOn = true;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_RecButton old) {
    super.didUpdateWidget(old);
    if (widget.state == RecordingState.recording) {
      _blinkTimer ??= Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => setState(() => _blinkOn = !_blinkOn),
      );
    } else {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _blinkOn = true;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _blinkTimer?.cancel();
    super.dispose();
  }

  void _onTap() {
    switch (widget.state) {
      case RecordingState.idle:
        widget.model.armRecording();
      case RecordingState.armed:
        widget.model.disarmRecording();
      case RecordingState.recording:
        widget.model.stopAndExportRecording();
      case RecordingState.exporting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (label, labelColor, isActive) = switch (widget.state) {
      RecordingState.idle => ('● REC', AppColors.recRed.withOpacity(0.5), false),
      RecordingState.armed => ('● ARM', AppColors.recRed, true),
      RecordingState.recording => (_blinkOn ? '■ REC' : '  REC', AppColors.recRed, true),
      RecordingState.exporting => ('SAVING', AppColors.textMuted, false),
    };

    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final glowOpacity = widget.state == RecordingState.armed
              ? 0.3 + _pulse.value * 0.4
              : widget.state == RecordingState.recording
                  ? 0.5
                  : 0.0;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.recRed.withOpacity(0.15)
                  : AppColors.elevated,
              borderRadius: BorderRadius.circular(10),
              border: isActive
                  ? Border.all(color: AppColors.recRed, width: 1.5)
                  : null,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.recRed.withOpacity(glowOpacity),
                        blurRadius: 12,
                        spreadRadius: 1,
                      )
                    ]
                  : [
                      const BoxShadow(
                          color: AppColors.shadowDark,
                          offset: Offset(3, 3),
                          blurRadius: 6),
                      const BoxShadow(
                          color: AppColors.shadowLight,
                          offset: Offset(-2, -2),
                          blurRadius: 5),
                    ],
            ),
            child: Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          );
        },
      ),
    );
  }
}

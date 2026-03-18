import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/track_type.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/neumorphic_style.dart';
import 'track_row.dart';

class SequencerGrid extends StatelessWidget {
  const SequencerGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: NeumorphicStyle.insetPanel(radius: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Grid header: step numbers
          _StepNumbers(),
          const SizedBox(height: 4),
          // Track rows
          ...TrackType.values.map((t) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: TrackRow(track: t),
              )),
          const SizedBox(height: 8),
          // Chaos / Clear buttons
          _GridControls(),
        ],
      ),
    );
  }
}

class _StepNumbers extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 66), // track label offset
        ...List.generate(16, (i) {
          final isBeat = i % 4 == 0;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: isBeat ? 2.5 : 1.5),
            child: SizedBox(
              width: isBeat ? 42 : 36,
              child: Text(
                isBeat ? '${i + 1}' : '·',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isBeat
                      ? AppColors.neonCyan.withOpacity(0.6)
                      : AppColors.textMuted.withOpacity(0.3),
                  fontSize: isBeat ? 10 : 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _GridControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.read<SequencerModel>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _CtrlButton(
          label: '⚡ CHAOS',
          color: AppColors.neonYellow,
          onTap: model.chaos,
        ),
        const SizedBox(width: 10),
        _CtrlButton(
          label: 'CLEAR',
          color: AppColors.textMuted,
          onTap: model.clearAll,
        ),
      ],
    );
  }
}

class _CtrlButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CtrlButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_CtrlButton> createState() => _CtrlButtonState();
}

class _CtrlButtonState extends State<_CtrlButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: NeumorphicStyle.glowButton(widget.color, active: _pressed),
        child: Text(
          widget.label,
          style: TextStyle(
            color: widget.color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

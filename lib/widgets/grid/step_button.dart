import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/track_type.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/neumorphic_style.dart';

class StepButton extends StatefulWidget {
  final TrackType track;
  final int stepIndex;
  final bool isActive;
  final bool isPlayhead;

  const StepButton({
    super.key,
    required this.track,
    required this.stepIndex,
    required this.isActive,
    required this.isPlayhead,
  });

  @override
  State<StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<StepButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isBeat = widget.stepIndex % 4 == 0;
    final trackColor = widget.track.color;

    return GestureDetector(
      onTap: () => context.read<SequencerModel>().toggleStep(widget.track, widget.stepIndex),
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: _pressed ? 34 : 38,
        height: _pressed ? 34 : 38,
        margin: EdgeInsets.symmetric(
          horizontal: _pressed ? 4 : 2,
          vertical: _pressed ? 5 : 3,
        ),
        decoration: widget.isPlayhead
            ? NeumorphicStyle.playheadStep(trackColor)
            : widget.isActive
                ? NeumorphicStyle.activeStep(trackColor)
                : NeumorphicStyle.inactiveStep(),
        child: widget.isActive
            // Active: centered LED dot
            ? Center(
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: trackColor.withOpacity(0.9),
                    boxShadow: [
                      BoxShadow(
                        color: trackColor.withOpacity(0.7),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              )
            : isBeat
                // Beat position marker: small notch at top-center (OP-1 style)
                ? Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 2,
                      height: 8,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        color: trackColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  )
                : null,
      ),
    );
  }
}

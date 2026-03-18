import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/track_type.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/app_colors.dart';
import 'step_button.dart';

class TrackRow extends StatelessWidget {
  final TrackType track;

  const TrackRow({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, (List<bool>, int)>(
      selector: (_, m) => (List.from(m.grid[track]!), m.currentStep),
      builder: (context, data, _) {
        final (steps, playhead) = data;
        return Row(
          children: [
            // Track label — OP-1 style engraved chip
            SizedBox(
              width: 56,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warmMid.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  track.label,
                  style: TextStyle(
                    color: track.color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // 16 step buttons with beat group dividers
            ...List.generate(16, (i) {
              return Row(
                children: [
                  if (i > 0 && i % 4 == 0)
                    Container(
                      width: 1,
                      height: 30,
                      color: AppColors.textMuted.withOpacity(0.2),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                    ),
                  StepButton(
                    track: track,
                    stepIndex: i,
                    isActive: steps[i],
                    isPlayhead: playhead == i,
                  ),
                ],
              );
            }),
          ],
        );
      },
    );
  }
}

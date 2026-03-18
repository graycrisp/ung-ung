import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sequencer_model.dart';
import '../theme/app_colors.dart';
import '../theme/neumorphic_style.dart';
import '../widgets/header/header_bar.dart';
import '../widgets/grid/sequencer_grid.dart';
import '../widgets/controls/xy_pad.dart';
import '../widgets/controls/drop_button.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          const HeaderBar(),

          // ── Main content ─────────────────────────────────────────────────
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left: Sequencer Grid (flex 7)
                const Expanded(
                  flex: 7,
                  child: SequencerGrid(),
                ),

                // Vertical divider
                Container(
                  width: 1,
                  color: AppColors.warmMid.withOpacity(0.3),
                ),

                // Right: XY Pad + Drop Button (flex 4)
                Expanded(
                  flex: 4,
                  child: _RightPanel(),
                ),
              ],
            ),
          ),

          // ── Footer ───────────────────────────────────────────────────────
          const _FooterBar(),
        ],
      ),
    );
  }
}

class _RightPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        decoration: NeumorphicStyle.raisedPanel(radius: 8),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // XY Pad label
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Text(
                    'ACID WASH',
                    style: const TextStyle(
                      color: AppColors.neonCyan,
                      fontSize: 10,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'XY PAD',
                    style: TextStyle(
                      color: AppColors.textMuted.withOpacity(0.5),
                      fontSize: 9,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),

            // XY Pad
            const Expanded(
              flex: 5,
              child: XYPad(),
            ),

            const SizedBox(height: 16),

            // Drop button
            const Expanded(
              flex: 3,
              child: DropButton(),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.warmMid.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '테크노는 공부가 아니라 놀이다',
            style: TextStyle(
              color: AppColors.textMuted.withOpacity(0.4),
              fontSize: 9,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          const _StatusIndicator(),
        ],
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator();

  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, (RecordingState, int)>(
      selector: (_, m) => (m.recordingState, m.recordingBar),
      builder: (context, data, _) {
        final (recState, bar) = data;

        final (dotColor, label) = switch (recState) {
          RecordingState.idle => (AppColors.neonGreen, 'AUDIO ENGINE READY'),
          RecordingState.armed => (AppColors.neonYellow, 'REC ARMED — PRESS PLAY'),
          RecordingState.recording => (AppColors.recRed, '● RECORDING  BAR ${bar + 1}/2'),
          RecordingState.exporting => (AppColors.neonCyan, 'EXPORTING WAV...'),
        };

        return Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
                boxShadow: [
                  BoxShadow(
                    color: dotColor.withOpacity(0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textMuted.withOpacity(0.5),
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        );
      },
    );
  }
}

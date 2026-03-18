import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/neumorphic_style.dart';

class DropButton extends StatefulWidget {
  const DropButton({super.key});

  @override
  State<DropButton> createState() => _DropButtonState();
}

class _DropButtonState extends State<DropButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<SequencerModel, bool>(
      selector: (_, m) => m.dropEngaged,
      builder: (context, dropEngaged, _) {
        final model = context.read<SequencerModel>();

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Label
            Text(
              'THE DROP',
              style: TextStyle(
                color: AppColors.neonOrange.withOpacity(0.7),
                fontSize: 10,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            // Main button
            GestureDetector(
              onTapDown: (_) => model.engageDrop(),
              onTapUp: (_) => model.releaseDrop(),
              onTapCancel: () => model.releaseDrop(),
              child: AnimatedBuilder(
                animation: _pulseAnim,
                builder: (ctx, child) {
                  return Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dropEngaged
                          ? AppColors.neonOrange.withOpacity(0.25)
                          : AppColors.elevated,
                      boxShadow: dropEngaged
                          ? [
                              BoxShadow(
                                color: AppColors.neonOrange
                                    .withOpacity(0.7 * _pulseAnim.value),
                                blurRadius: 30 * _pulseAnim.value,
                                spreadRadius: 6 * _pulseAnim.value,
                              ),
                            ]
                          : [
                              const BoxShadow(
                                color: AppColors.shadowDark,
                                offset: Offset(5, 5),
                                blurRadius: 10,
                              ),
                              const BoxShadow(
                                color: AppColors.shadowLight,
                                offset: Offset(-4, -4),
                                blurRadius: 8,
                              ),
                            ],
                      border: dropEngaged
                          ? Border.all(
                              color: AppColors.neonOrange.withOpacity(0.9),
                              width: 2,
                            )
                          : Border.all(
                              color: AppColors.neonOrange.withOpacity(0.3),
                              width: 1,
                            ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dropEngaged ? '▼▼▼' : '▼',
                            style: TextStyle(
                              color: dropEngaged
                                  ? AppColors.neonOrange
                                  : AppColors.neonOrange.withOpacity(0.5),
                              fontSize: dropEngaged ? 18 : 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dropEngaged ? 'HOLD...' : 'DROP',
                            style: TextStyle(
                              color: dropEngaged
                                  ? AppColors.neonOrange
                                  : AppColors.neonOrange.withOpacity(0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              dropEngaged ? 'release for THE BOOM' : 'hold to kill bass',
              style: TextStyle(
                color: AppColors.textMuted.withOpacity(0.5),
                fontSize: 9,
                letterSpacing: 1,
              ),
            ),
          ],
        );
      },
    );
  }
}

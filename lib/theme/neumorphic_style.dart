import 'package:flutter/material.dart';
import 'app_colors.dart';

class NeumorphicStyle {
  NeumorphicStyle._();

  /// Raised (extruded) panel — appears to float above surface
  static BoxDecoration raisedPanel({double radius = 12}) => BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(4, 4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.shadowLight,
            offset: Offset(-3, -3),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      );

  /// Inset panel — pressed into the surface
  static BoxDecoration insetPanel({double radius = 8}) => BoxDecoration(
        color: AppColors.hardwarePanel,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          const BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(-2, -2),
            blurRadius: 6,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.shadowLight.withOpacity(0.4),
            offset: const Offset(2, 2),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      );

  /// Step button: active/lit state
  static BoxDecoration activeStep(Color trackColor) => BoxDecoration(
        color: trackColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: trackColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: trackColor.withOpacity(0.55),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      );

  /// Step button: inactive (sunken) state — warm pad face
  static BoxDecoration inactiveStep() => BoxDecoration(
        color: AppColors.warmMid,
        borderRadius: BorderRadius.circular(7),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(2, 2),
            blurRadius: 4,
          ),
          BoxShadow(
            color: AppColors.shadowLight,
            offset: Offset(-1, -1),
            blurRadius: 3,
          ),
        ],
      );

  /// Playhead state — pink pulse
  static BoxDecoration playheadStep(Color trackColor) => BoxDecoration(
        color: trackColor.withOpacity(0.30),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.stepPlayhead, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.stepPlayhead.withOpacity(0.7),
            blurRadius: 14,
            spreadRadius: 2,
          ),
        ],
      );

  /// Neon glow button (transport, chaos, etc.)
  static BoxDecoration glowButton(Color color, {bool active = false}) =>
      BoxDecoration(
        color: active ? color.withOpacity(0.2) : AppColors.elevated,
        borderRadius: BorderRadius.circular(10),
        border: active ? Border.all(color: color, width: 1.5) : null,
        boxShadow: active
            ? [
                BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 12,
                    spreadRadius: 1),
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
      );

  /// OP-1 LCD screen panel
  static BoxDecoration screenPanel({double radius = 8}) => BoxDecoration(
        color: AppColors.screenBg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.screenGlow, width: 1),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(-1, -1),
            blurRadius: 4,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(1, 1),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      );
}

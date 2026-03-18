import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Base surfaces (warm hardware palette)
  static const Color background = Color(0xFF141210);
  static const Color surface = Color(0xFF1C1916);
  static const Color elevated = Color(0xFF252018);

  // Hardware panel surfaces
  static const Color hardwarePanel = Color(0xFF2A2520);
  static const Color warmMid = Color(0xFF3D3530);

  // OP-1 LCD screen
  static const Color screenBg = Color(0xFF0F1A0F);
  static const Color screenGlow = Color(0xFF1A3A1A);

  // Cyberpunk neons (unchanged)
  static const Color neonCyan = Color(0xFF00F5FF);
  static const Color neonPink = Color(0xFFFF00A0);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonOrange = Color(0xFFFF6B00);
  static const Color neonYellow = Color(0xFFFFE600);

  // Step button states
  static const Color stepActive = Color(0xFF00F5FF);
  static const Color stepInactive = Color(0xFF3D3530);
  static const Color stepPlayhead = Color(0xFFFF00A0);

  // Track accent colors (unchanged)
  static const Color kickColor = Color(0xFFFF6B00);
  static const Color hihatColor = Color(0xFF00F5FF);
  static const Color clapColor = Color(0xFFFF00A0);
  static const Color synthColor = Color(0xFF00FF88);

  // Shadow colors for neumorphism (warm-tinted)
  static const Color shadowDark = Color(0xFF080604);
  static const Color shadowLight = Color(0xFF3A3228);

  // Text (warm-tinted)
  static const Color textPrimary = Color(0xFFE8E0D0);
  static const Color textMuted = Color(0xFF7A6E60);

  // Recording
  static const Color recRed = Color(0xFFFF2D2D);
}

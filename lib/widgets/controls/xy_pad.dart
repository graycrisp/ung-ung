import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sequencer_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/neumorphic_style.dart';

class XYPad extends StatefulWidget {
  const XYPad({super.key});

  @override
  State<XYPad> createState() => _XYPadState();
}

class _XYPadState extends State<XYPad> {
  // Local state for the dot position — avoids global rebuild on every move
  double _x = 0.85;
  double _y = 0.05;
  bool _touching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final model = context.read<SequencerModel>();
    _x = model.filterX;
    _y = model.filterY;
  }

  void _update(Offset local, BoxConstraints constraints, SequencerModel model) {
    final x = (local.dx / constraints.maxWidth).clamp(0.0, 1.0);
    // Y inverted: top of pad = high resonance (y=1.0)
    final y = (1.0 - local.dy / constraints.maxHeight).clamp(0.0, 1.0);
    setState(() {
      _x = x;
      _y = y;
    });
    // Direct audio call — no notifyListeners to avoid rebuilding whole tree
    model.updateFilterAudio(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.read<SequencerModel>();

    return Container(
      decoration: NeumorphicStyle.insetPanel(radius: 12),
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          return GestureDetector(
            onPanStart: (d) {
              setState(() => _touching = true);
              _update(d.localPosition, constraints, model);
            },
            onPanUpdate: (d) => _update(d.localPosition, constraints, model),
            onPanEnd: (_) => setState(() => _touching = false),
            child: CustomPaint(
              painter: _XYPadPainter(x: _x, y: _y, touching: _touching),
              size: Size(constraints.maxWidth, constraints.maxHeight),
            ),
          );
        },
      ),
    );
  }
}

class _XYPadPainter extends CustomPainter {
  final double x;
  final double y;
  final bool touching;

  const _XYPadPainter({
    required this.x,
    required this.y,
    required this.touching,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final px = x * w;
    final py = (1.0 - y) * h;

    // Background gradient — subtle frequency "heat map"
    final bgGrad = RadialGradient(
      center: Alignment(x * 2 - 1, (1 - y) * 2 - 1),
      radius: 0.8,
      colors: [
        AppColors.neonCyan.withOpacity(0.04),
        AppColors.neonPink.withOpacity(0.03),
        Colors.transparent,
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = bgGrad.createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = AppColors.neonCyan.withOpacity(0.1)
      ..strokeWidth = 0.5;
    for (int i = 1; i < 8; i++) {
      canvas.drawLine(
          Offset(w * i / 8, 0), Offset(w * i / 8, h), gridPaint);
      canvas.drawLine(
          Offset(0, h * i / 8), Offset(w, h * i / 8), gridPaint);
    }

    // Crosshair lines
    final crossPaint = Paint()
      ..color = AppColors.neonCyan.withOpacity(0.35)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(px, 0), Offset(px, h), crossPaint);
    canvas.drawLine(Offset(0, py), Offset(w, py), crossPaint);

    // Glow trail
    if (touching) {
      final glowPaint = Paint()
        ..color = AppColors.neonCyan.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(Offset(px, py), 30, glowPaint);
    }

    // Outer ring
    final ringPaint = Paint()
      ..color = touching
          ? AppColors.neonCyan.withOpacity(0.8)
          : AppColors.neonCyan.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = touching
          ? const MaskFilter.blur(BlurStyle.outer, 6)
          : null;
    canvas.drawCircle(Offset(px, py), 10, ringPaint);

    // Inner dot
    final dotPaint = Paint()
      ..color = touching ? Colors.white : AppColors.neonCyan;
    canvas.drawCircle(Offset(px, py), 4, dotPaint);

    // Labels
    _paintLabel(canvas, 'CUTOFF →', Offset(8, h - 16), AppColors.neonCyan.withOpacity(0.5));
    _paintLabel(canvas, '↑ RES', const Offset(8, 8), AppColors.neonCyan.withOpacity(0.5));

    // Current value indicators
    final freqHz = 80.0 * math.pow(16000.0 / 80.0, x);
    final resVal = 0.1 + y * 17.9;
    final freqLabel = freqHz >= 1000
        ? '${(freqHz / 1000).toStringAsFixed(1)}kHz'
        : '${freqHz.toStringAsFixed(0)}Hz';
    _paintLabel(
      canvas,
      '$freqLabel  Q:${resVal.toStringAsFixed(1)}',
      Offset(w / 2 - 30, h - 16),
      AppColors.textMuted.withOpacity(0.7),
    );
  }

  void _paintLabel(Canvas canvas, String text, Offset pos, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontFamily: 'monospace',
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(_XYPadPainter old) =>
      old.x != x || old.y != y || old.touching != touching;
}

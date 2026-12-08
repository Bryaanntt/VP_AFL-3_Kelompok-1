import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/pets & time/pet_stage.dart';
import '../../../domain/models/pets & time/pet_status.dart';

/// The 2D picture of a pet, drawn in code. It only draws what it is given
/// and knows no ViewModel, repository or service (NFR-ARS-02):
///  - [appearance] picks the character (rabbit, bear or cat)
///  - [stage] decides the size (a baby is smaller than an adult)
///  - [status] decides the face (happy, hungry, tired or sick)
class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.appearance,
    required this.status,
    required this.stage,
  });

  final int appearance;
  final PetStatus status;
  final PetStage stage;

  double get _size => switch (stage) {
    PetStage.bayi => 140,
    PetStage.remaja => 180,
    PetStage.dewasa => 220,
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _size,
      height: _size,
      child: CustomPaint(
        size: Size.infinite,
        painter: _PetPainter(appearance: appearance, status: status),
      ),
    );
  }
}

class _PetPainter extends CustomPainter {
  const _PetPainter({required this.appearance, required this.status});

  final int appearance;
  final PetStatus status;

  // One body colour per character: rabbit, bear, cat.
  static const List<Color> _bodyColors = [
    Color(0xFFFFF0C8),
    Color(0xFFFFFFFF),
    Color(0xFFDDEBFF),
  ];
  static const Color _ink = Color(0xFF3B3B3B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final look = appearance % _bodyColors.length;

    final base = _bodyColors[look];
    // A sick pet looks pale and greenish.
    final bodyColor = status == PetStatus.sakit
        ? Color.lerp(base, const Color(0xFFB8C9B0), 0.6)!
        : base;

    final fill = Paint()..color = bodyColor;
    final ink = Paint()..color = _ink;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Ears first, so the body covers their bottom part.
    switch (look) {
      case 0: // rabbit
        _oval(
          canvas,
          Offset(w * 0.36, h * 0.2),
          w * 0.14,
          h * 0.36,
          -0.15,
          fill,
          line,
        );
        _oval(
          canvas,
          Offset(w * 0.64, h * 0.2),
          w * 0.14,
          h * 0.36,
          0.15,
          fill,
          line,
        );
      case 1: // bear
        for (final x in [0.25, 0.75]) {
          canvas.drawCircle(Offset(w * x, h * 0.3), w * 0.09, fill);
          canvas.drawCircle(Offset(w * x, h * 0.3), w * 0.09, line);
        }
      default: // cat
        _triangle(
          canvas,
          Offset(w * 0.18, h * 0.42),
          Offset(w * 0.26, h * 0.1),
          Offset(w * 0.44, h * 0.34),
          fill,
          line,
        );
        _triangle(
          canvas,
          Offset(w * 0.82, h * 0.42),
          Offset(w * 0.74, h * 0.1),
          Offset(w * 0.56, h * 0.34),
          fill,
          line,
        );
    }

    // Body.
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.6),
      width: w * 0.82,
      height: h * 0.62,
    );
    canvas.drawOval(bodyRect, fill);
    canvas.drawOval(bodyRect, line);

    // Cheeks (not when sick).
    if (status != PetStatus.sakit) {
      final cheek = Paint()
        ..color = const Color(0xFFFFB3C1).withValues(alpha: 0.6);
      for (final x in [0.23, 0.77]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * x, h * 0.67),
            width: w * 0.11,
            height: h * 0.065,
          ),
          cheek,
        );
      }
    }

    // Eyes and mouth follow the status.
    final eyeY = h * 0.58;
    final r = w * 0.03;
    for (final x in [0.33, 0.67]) {
      _drawEye(canvas, Offset(w * x, eyeY), r, ink, line);
    }
    _drawMouth(canvas, Offset(w * 0.5, h * 0.66), w, h, ink, line);
  }

  void _drawEye(Canvas canvas, Offset p, double r, Paint ink, Paint line) {
    switch (status) {
      case PetStatus.sehat:
      case PetStatus.lapar:
        canvas.drawCircle(p, r, ink);
      case PetStatus.lelah: // half closed
        canvas.drawLine(
          Offset(p.dx - r * 1.3, p.dy),
          Offset(p.dx + r * 1.3, p.dy),
          line,
        );
      case PetStatus.sakit: // a small cross
        canvas.drawLine(
          Offset(p.dx - r, p.dy - r),
          Offset(p.dx + r, p.dy + r),
          line,
        );
        canvas.drawLine(
          Offset(p.dx + r, p.dy - r),
          Offset(p.dx - r, p.dy + r),
          line,
        );
    }
  }

  void _drawMouth(
    Canvas canvas,
    Offset m,
    double w,
    double h,
    Paint ink,
    Paint line,
  ) {
    switch (status) {
      case PetStatus.sehat: // smile
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(m.dx, m.dy - h * 0.02),
            width: w * 0.12,
            height: h * 0.08,
          ),
          0,
          math.pi,
          false,
          line,
        );
      case PetStatus.lapar: // open mouth
        canvas.drawOval(
          Rect.fromCenter(center: m, width: w * 0.08, height: h * 0.07),
          ink,
        );
      case PetStatus.lelah: // flat mouth
        canvas.drawLine(
          Offset(m.dx - w * 0.04, m.dy),
          Offset(m.dx + w * 0.04, m.dy),
          line,
        );
      case PetStatus.sakit: // frown
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(m.dx, m.dy + h * 0.03),
            width: w * 0.1,
            height: h * 0.07,
          ),
          math.pi,
          math.pi,
          false,
          line,
        );
    }
  }

  void _oval(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    double angle,
    Paint fill,
    Paint line,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: height,
    );
    canvas.drawOval(rect, fill);
    canvas.drawOval(rect, line);
    canvas.restore();
  }

  void _triangle(
    Canvas canvas,
    Offset a,
    Offset b,
    Offset c,
    Paint fill,
    Paint line,
  ) {
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _PetPainter oldDelegate) =>
      oldDelegate.appearance != appearance || oldDelegate.status != status;
}

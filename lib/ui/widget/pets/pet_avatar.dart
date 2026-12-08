import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/pets & time/pet_stage.dart';
import '../../../domain/models/pets & time/pet_status.dart';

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

  double get _width => switch (stage) {
    PetStage.bayi => 130,
    PetStage.remaja => 170,
    PetStage.dewasa => 210,
  };

  static const double _aspect = 1.25;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _width,
      height: _width * _aspect,
      child: CustomPaint(
        size: Size.infinite,
        painter: _PetPainter(
          appearance: appearance,
          status: status,
          stage: stage,
        ),
      ),
    );
  }
}

class _StageLook {
  const _StageLook({
    required this.headCy,
    required this.headW,
    required this.headH,
    required this.bodyCy,
    required this.bodyW,
    required this.bodyH,
    required this.legLen,
    required this.legW,
    required this.whiskerCount,
    required this.whiskerOut,
    required this.eyeR,
    required this.earScale,
    required this.tailScale,
  });

  final double headCy;
  final double headW;
  final double headH;
  final double bodyCy;
  final double bodyW;
  final double bodyH;
  final double legLen;
  final double legW;
  final int whiskerCount; 
  final double whiskerOut; 
  final double eyeR;
  final double earScale;
  final double tailScale;

  static const _StageLook bayi = _StageLook(
    headCy: 0.40,
    headW: 0.78,
    headH: 0.52,
    bodyCy: 0.76,
    bodyW: 0.46,
    bodyH: 0.26,
    legLen: 0.07,
    legW: 0.14,
    whiskerCount: 2,
    whiskerOut: 0.03,
    eyeR: 0.048,
    earScale: 0.8,
    tailScale: 0.55,
  );

  static const _StageLook remaja = _StageLook(
    headCy: 0.34,
    headW: 0.66,
    headH: 0.42,
    bodyCy: 0.67,
    bodyW: 0.50,
    bodyH: 0.38,
    legLen: 0.12,
    legW: 0.12,
    whiskerCount: 2,
    whiskerOut: 0.08,
    eyeR: 0.036,
    earScale: 0.9,
    tailScale: 0.8,
  );

  static const _StageLook dewasa = _StageLook(
    headCy: 0.31,
    headW: 0.58,
    headH: 0.38,
    bodyCy: 0.62,
    bodyW: 0.58,
    bodyH: 0.42,
    legLen: 0.17,
    legW: 0.12,
    whiskerCount: 3,
    whiskerOut: 0.14,
    eyeR: 0.028,
    earScale: 1.0,
    tailScale: 1.0,
  );

  static _StageLook of(PetStage stage) => switch (stage) {
    PetStage.bayi => bayi,
    PetStage.remaja => remaja,
    PetStage.dewasa => dewasa,
  };
}

class _PetPainter extends CustomPainter {
  const _PetPainter({
    required this.appearance,
    required this.status,
    required this.stage,
  });

  final int appearance;
  final PetStatus status;
  final PetStage stage;

  static const List<Color> _bodyColors = [
    Color(0xFFFFF0C8),
    Color(0xFFFFFFFF),
    Color(0xFFDDEBFF),
  ];
  static const Color _ink = Color(0xFF3B3B3B);
  static const Color _belly = Color(0xFFFFE9C7);
  static const Color _nose = Color(0xFFE58A9B);
  static const Color _scarf = Color(0xFFE5575B);
  static const Color _gold = Color(0xFFF2B632);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final k = _StageLook.of(stage);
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
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = w * 0.5;
    final headCy = h * k.headCy;
    final hw = w * k.headW;
    final hh = h * k.headH;
    final headTop = headCy - hh / 2;
    final headBottom = headCy + hh / 2;

    final bodyCy = h * k.bodyCy;
    final bw = w * k.bodyW;
    final bh = h * k.bodyH;
    final bodyBottom = bodyCy + bh / 2;

    _oval(
      canvas,
      Offset(cx + bw * 0.5, bodyCy + bh * 0.1),
      w * 0.17 * k.tailScale,
      h * 0.06 * k.tailScale,
      -0.6,
      fill,
      line,
    );

    final legW = w * k.legW;
    final legLen = h * k.legLen;
    final legTop = bodyBottom - h * 0.04;
    for (final side in [-1.0, 1.0]) {
      final legCx = cx + side * bw * 0.26;
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(legCx - legW / 2, legTop, legW, legLen),
        Radius.circular(legW * 0.5),
      );
      canvas.drawRRect(leg, fill);
      canvas.drawRRect(leg, line);
      // Foot: a flat oval at the bottom of the leg (wider on an adult).
      final footW = legW * (stage == PetStage.dewasa ? 1.6 : 1.3);
      final foot = Rect.fromCenter(
        center: Offset(legCx, legTop + legLen),
        width: footW,
        height: h * 0.035,
      );
      canvas.drawOval(foot, fill);
      canvas.drawOval(foot, line);
    }

    _drawEars(canvas, look, k, cx, hw, hh, headCy, headTop, h, w, fill, line);

    final bodyRect = Rect.fromCenter(
      center: Offset(cx, bodyCy),
      width: bw,
      height: bh,
    );
    canvas.drawOval(bodyRect, fill);
    canvas.drawOval(bodyRect, line);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, bodyCy + bh * 0.12),
        width: bw * 0.52,
        height: bh * 0.58,
      ),
      Paint()..color = _belly.withValues(alpha: 0.9),
    );

    if (stage == PetStage.remaja) {
      final band = Rect.fromCenter(
        center: Offset(cx, headBottom),
        width: hw * 0.56,
        height: h * 0.04,
      );
      final scarf = Paint()..color = _scarf;
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, Radius.circular(h * 0.02)),
        scarf,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, Radius.circular(h * 0.02)),
        line,
      );
      // The knot hanging down.
      final knot = Path()
        ..moveTo(cx + hw * 0.08, headBottom + h * 0.01)
        ..lineTo(cx + hw * 0.2, headBottom + h * 0.07)
        ..lineTo(cx + hw * 0.02, headBottom + h * 0.05)
        ..close();
      canvas.drawPath(knot, scarf);
      canvas.drawPath(knot, line);
    } else if (stage == PetStage.dewasa) {
      final band = Rect.fromCenter(
        center: Offset(cx, headBottom),
        width: hw * 0.6,
        height: h * 0.03,
      );
      final collar = Paint()..color = _scarf;
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, Radius.circular(h * 0.015)),
        collar,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, Radius.circular(h * 0.015)),
        line,
      );
      final bell = Offset(cx, headBottom + h * 0.035);
      canvas.drawCircle(bell, w * 0.03, Paint()..color = _gold);
      canvas.drawCircle(bell, w * 0.03, line);
    }

    final headRect = Rect.fromCenter(
      center: Offset(cx, headCy),
      width: hw,
      height: hh,
    );
    canvas.drawOval(headRect, fill);
    canvas.drawOval(headRect, line);

    // A baby has a little curl of hair on top.
    if (stage == PetStage.bayi) {
      final tuft = Path()
        ..moveTo(cx - w * 0.02, headTop + h * 0.005)
        ..quadraticBezierTo(
          cx - w * 0.05,
          headTop - h * 0.05,
          cx + w * 0.03,
          headTop - h * 0.04,
        );
      canvas.drawPath(tuft, line);
    }

    if (status != PetStatus.sakit) {
      final cheek = Paint()
        ..color = const Color(0xFFFFB3C1).withValues(alpha: 0.6);
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx + side * hw * 0.33, headCy + hh * 0.22),
            width: hw * 0.16,
            height: hh * 0.13,
          ),
          cheek,
        );
      }
    }

    final eyeY = headCy + hh * 0.06;
    final r = w * k.eyeR;
    for (final side in [-1.0, 1.0]) {
      final p = Offset(cx + side * hw * 0.2, eyeY);
      _drawEye(canvas, p, r, ink, line);
      if (stage == PetStage.dewasa) {
        canvas.drawLine(
          Offset(p.dx - r * 1.4, p.dy - r * 2.2),
          Offset(p.dx + r * 1.4, p.dy - r * 2.6),
          line,
        );
      }
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, headCy + hh * 0.17),
        width: hw * 0.07,
        height: hh * 0.06,
      ),
      Paint()..color = _nose,
    );
    _drawMouth(canvas, Offset(cx, headCy + hh * 0.29), hw, hh, ink, line);
    _drawWhiskers(canvas, k, cx, headCy, hw, hh, w);
  }

  void _drawEars(
    Canvas canvas,
    int look,
    _StageLook k,
    double cx,
    double hw,
    double hh,
    double headCy,
    double headTop,
    double h,
    double w,
    Paint fill,
    Paint line,
  ) {
    switch (look) {
      case 0: // rabbit
        final earH = h * 0.22 * k.earScale;
        final earY = headTop - earH * 0.2 + h * 0.03;
        _oval(canvas, Offset(cx - hw * 0.2, earY), w * 0.13, earH, -0.15, fill,
            line);
        _oval(canvas, Offset(cx + hw * 0.2, earY), w * 0.13, earH, 0.15, fill,
            line);
      case 1: // bear
        for (final side in [-1.0, 1.0]) {
          final c = Offset(cx + side * hw * 0.38, headTop + hh * 0.1);
          canvas.drawCircle(c, hw * 0.14, fill);
          canvas.drawCircle(c, hw * 0.14, line);
        }
      default: // cat
        for (final side in [-1.0, 1.0]) {
          _triangle(
            canvas,
            Offset(cx + side * hw * 0.46, headCy - hh * 0.12),
            Offset(cx + side * hw * 0.30, headTop - hh * 0.22),
            Offset(cx + side * hw * 0.08, headTop + hh * 0.04),
            fill,
            line,
          );
        }
    }
  }

  void _drawWhiskers(
    Canvas canvas,
    _StageLook k,
    double cx,
    double headCy,
    double hw,
    double hh,
    double w,
  ) {
    final whisker = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012
      ..strokeCap = StrokeCap.round;

    final startDx = hw * 0.14;
    final endDx = hw / 2 + w * k.whiskerOut;
    final length = endDx - startDx;
    final y0 = headCy + hh * 0.2;
    final angles = k.whiskerCount == 3
        ? const [-0.3, 0.0, 0.3]
        : const [-0.14, 0.14];

    for (final side in [-1.0, 1.0]) {
      for (final a in angles) {
        final start = Offset(cx + side * startDx, y0);
        final end = Offset(
          start.dx + side * math.cos(a) * length,
          start.dy + math.sin(a) * length,
        );
        canvas.drawLine(start, end, whisker);
      }
    }
  }

  void _drawEye(Canvas canvas, Offset p, double r, Paint ink, Paint line) {
    switch (status) {
      case PetStatus.sehat:
      case PetStatus.lapar:
        canvas.drawCircle(p, r, ink);
        // A baby (and a teen) has a sparkle in the eye.
        if (stage != PetStage.dewasa) {
          canvas.drawCircle(
            Offset(p.dx + r * 0.35, p.dy - r * 0.35),
            r * 0.35,
            Paint()..color = Colors.white,
          );
        }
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
    double hw,
    double hh,
    Paint ink,
    Paint line,
  ) {
    switch (status) {
      case PetStatus.sehat: // smile
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(m.dx, m.dy - hh * 0.05),
            width: hw * 0.2,
            height: hh * 0.14,
          ),
          0,
          math.pi,
          false,
          line,
        );
      case PetStatus.lapar: // open mouth
        canvas.drawOval(
          Rect.fromCenter(center: m, width: hw * 0.12, height: hh * 0.13),
          ink,
        );
      case PetStatus.lelah: // flat mouth
        canvas.drawLine(
          Offset(m.dx - hw * 0.06, m.dy),
          Offset(m.dx + hw * 0.06, m.dy),
          line,
        );
      case PetStatus.sakit: // frown
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(m.dx, m.dy + hh * 0.06),
            width: hw * 0.16,
            height: hh * 0.13,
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
      oldDelegate.appearance != appearance ||
      oldDelegate.status != status ||
      oldDelegate.stage != stage;
}
import 'dart:math' as math;

import 'package:flutter/material.dart';

class HomeNavIcon extends StatelessWidget {
  const HomeNavIcon({
    super.key,
    required this.color,
    required this.holeColor,
  });

  final Color color;
  final Color holeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _HomeNavPainter(color: color, holeColor: holeColor),
      ),
    );
  }
}

class _HomeNavPainter extends CustomPainter {
  const _HomeNavPainter({required this.color, required this.holeColor});

  final Color color;
  final Color holeColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);

    final Paint fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path house = Path()
      ..moveTo(2.6, 12.0)
      ..lineTo(12.1, 3.0)
      ..quadraticBezierTo(14.0, 1.3, 15.9, 3.0)
      ..lineTo(25.4, 12.0)
      ..lineTo(25.4, 24.1)
      ..quadraticBezierTo(25.4, 26.2, 23.3, 26.2)
      ..lineTo(4.7, 26.2)
      ..quadraticBezierTo(2.6, 26.2, 2.6, 24.1)
      ..close();

    canvas.drawPath(house, fill);

    final RRect slot = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(14, 22.3),
        width: 7.2,
        height: 2.3,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(slot, Paint()..color = holeColor);
  }

  @override
  bool shouldRepaint(_HomeNavPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.holeColor != holeColor;
  }
}

class SearchNavIcon extends StatelessWidget {
  const SearchNavIcon({
    super.key,
    required this.color,
    required this.holeColor,
  });

  final Color color;
  final Color holeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _SearchNavPainter(color: color, holeColor: holeColor),
      ),
    );
  }
}

class _SearchNavPainter extends CustomPainter {
  const _SearchNavPainter({required this.color, required this.holeColor});

  final Color color;
  final Color holeColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);

    final Paint white = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint handle = Paint()
      ..color = color
      ..strokeWidth = 3.3
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawCircle(const Offset(11.1, 11.1), 9.0, white);

    canvas.drawCircle(
      const Offset(12.6, 9.9),
      6.2,
      Paint()..color = holeColor,
    );

    canvas.drawLine(
      const Offset(17.0, 17.0),
      const Offset(24.6, 24.6),
      handle,
    );
  }

  @override
  bool shouldRepaint(_SearchNavPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.holeColor != holeColor;
  }
}

class TagNavIcon extends StatelessWidget {
  const TagNavIcon({
    super.key,
    required this.holeColor,
  });

  final Color holeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.5),
        ),
        child: Center(
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Icon(
              Icons.local_offer_rounded,
              size: 17,
              color: holeColor,
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileNavIcon extends StatelessWidget {
  const ProfileNavIcon({super.key, this.color = Colors.white});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _ProfileNavPainter(color: color),
      ),
    );
  }
}

class _ProfileNavPainter extends CustomPainter {
  const _ProfileNavPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);

    final Paint fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: const Offset(14, 14), radius: 12.5)),
    );

    canvas.drawCircle(const Offset(14, 10.4), 4.2, fill);

    final Path shoulders = Path()
      ..moveTo(4.6, 26.5)
      ..cubicTo(5.6, 19.7, 8.6, 17.4, 14, 17.4)
      ..cubicTo(19.4, 17.4, 22.4, 19.7, 23.4, 26.5)
      ..close();
    canvas.drawPath(shoulders, fill);

    canvas.restore();

    final Paint ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..isAntiAlias = true;
    canvas.drawCircle(const Offset(14, 14), 12.4, ring);
  }

  @override
  bool shouldRepaint(_ProfileNavPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

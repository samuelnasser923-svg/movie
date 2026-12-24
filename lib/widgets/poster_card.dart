import 'package:flutter/material.dart';

import 'rating_badge.dart';

class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.image,
    required this.width,
    this.radius = 16,
    this.showBadge = true,
    this.badgeCompact = true,
    this.badgeTop = 8,
    this.badgeLeft = 8,
  });

  final String image;
  final double width;
  final double radius;
  final bool showBadge;
  final bool badgeCompact;
  final double badgeTop;
  final double badgeLeft;

  @override
  Widget build(BuildContext context) {
    final double height = width * 1.5;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
              if (showBadge)
                Positioned(
                  top: badgeTop,
                  left: badgeLeft,
                  child: RatingBadge(compact: badgeCompact),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

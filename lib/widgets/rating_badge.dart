import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    this.rating = 7.7,
    this.compact = false,
  });

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double horizontal = compact ? 9 : 12;
    final double vertical = compact ? 4 : 5;
    final double fontSize = compact ? 12 : 14.5;
    final double starSize = compact ? 13.5 : 16;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: vertical,
      ),
      decoration: BoxDecoration(
        color: AppColors.badge,
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              height: 1,
              color: Colors.white,
            ),
          ),
          SizedBox(width: compact ? 4 : 5),
          Icon(
            Icons.star_rounded,
            size: starSize,
            color: AppColors.yellow,
          ),
        ],
      ),
    );
  }
}

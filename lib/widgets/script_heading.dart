import 'package:flutter/material.dart';

/// A display script line that is scaled to the exact box used in the design.
class ScriptHeading extends StatelessWidget {
  const ScriptHeading({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    required this.fontFamily,
    this.variationWeight,
    this.color = Colors.white,
    this.fontSize = 150,
  });

  final String text;
  final double width;
  final double height;
  final String fontFamily;
  final double? variationWeight;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: 1,
      color: color,
      fontVariations: variationWeight == null
          ? null
          : <FontVariation>[FontVariation('wght', variationWeight!)],
    );

    return SizedBox(
      width: width,
      height: height,
      child: FittedBox(
        fit: BoxFit.fill,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
          style: style,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class Pallete {
  static const Color backgroundColor = Color.fromRGBO(24, 24, 32, 1);
  static const Color gradient1 = Color.fromRGBO(187, 63, 221, 1);
  static const Color gradient2 = Color.fromRGBO(251, 109, 169, 1);
  static const Color gradient3 = Color.fromRGBO(255, 159, 124, 1);
  static const Color borderColor = Color.fromRGBO(52, 51, 67, 1);
  static const Color whiteColor = Colors.white;

  static const Color surfaceColor = Color.fromRGBO(34, 34, 46, 1);
  static const Color hintColor = Color.fromRGBO(145, 145, 165, 1);
  static const Color errorColor = Color.fromRGBO(255, 107, 107, 1);
  static const Color errorBackground = Color.fromRGBO(255, 107, 107, 0.12);
  static const Color glowColor = Color.fromRGBO(187, 63, 221, 0.35);

  
  static const Color cardColor = Color.fromRGBO(34, 34, 46, 0.72);
  static const Color cardBorder = Color.fromRGBO(255, 255, 255, 0.08);
  static const Color rainColor = Color.fromRGBO(110, 180, 255, 1);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [gradient1, gradient2, gradient3],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  
  
  
  static RadialGradient backdrop(Color tint) {
    const steps = 10;
    return RadialGradient(
      center: Alignment.topCenter,
      radius: 1.4,
      colors: [
        for (var i = 0; i <= steps; i++)
          Color.lerp(
            tint,
            backgroundColor,
            Curves.easeInOut.transform(i / steps),
          )!,
      ],
      stops: [for (var i = 0; i <= steps; i++) i / steps],
    );
  }
}

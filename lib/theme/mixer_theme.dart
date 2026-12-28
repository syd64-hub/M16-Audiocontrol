import 'package:flutter/material.dart';

/// Peavey DR-Series inspired metallic dark slate & warm amber palette
/// tailored for high-contrast landscape Android tablet touch control.
class MixerTheme {
  static const Color bgDarkest = Color(0xFF101215);
  static const Color bgRecessed = Color(0xFF16191D);
  static const Color bgPanel = Color(0xFF3A3D42);
  static const Color bgStrip = Color(0xFF474B50);
  static const Color bgStripAlt = Color(0xFF3F4348);
  static const Color bgControlOff = Color(0xFF2B2E33);
  static const Color border = Color(0xFF23262A);
  static const Color borderLight = Color(0xFF60646A);

  static const Color amber = Color(0xFFF39C12);
  static const Color amberDim = Color(0xFFB8730B);
  static const Color textPrimary = Color(0xFFF1F3F5);
  static const Color textSecondary = Color(0xFFADB5BD);
  static const Color textMuted = Color(0xFF7B828A);

  static const Color meterGreen = Color(0xFF2ECC71);
  static const Color meterYellow = Color(0xFFF1C40F);
  static const Color meterRed = Color(0xFFE74C3C);

  static const List<Color> groupColors = [
    Color(0xFFE74C3C), // Group 1: Red
    Color(0xFFF1C40F), // Group 2: Yellow
    Color(0xFF3498DB), // Group 3: Blue
    Color(0xFF2ECC71), // Group 4: Green
  ];

  static const List<Color> eqBandColors = [
    Color(0xFFF1C40F),
    Color(0xFFE74C3C),
    Color(0xFF2ECC71),
    Color(0xFF00BCD4),
    Color(0xFF9B59B6),
    Color(0xFF3498DB),
    Color(0xFFFF7043),
    Color(0xFFAED581),
  ];

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDarkest,
      colorScheme: const ColorScheme.dark(
        primary: amber,
        secondary: amber,
        surface: bgPanel,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: textPrimary, fontSize: 12.5),
        bodySmall: TextStyle(color: textSecondary, fontSize: 11),
      ),
      useMaterial3: true,
    );
  }
}

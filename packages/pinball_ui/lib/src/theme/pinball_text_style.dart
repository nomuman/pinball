import 'package:flutter/widgets.dart';
import 'package:pinball_ui/gen/fonts.gen.dart';
import 'package:pinball_ui/pinball_ui.dart';

/// Different [TextStyle] used in the game
abstract class PinballTextStyle {
  /// Flutter registers fonts declared in a package under this prefix.
  static const fontFamily = 'packages/pinball_ui/${FontFamily.lineSeedJp}';

  /// Font size: 28 | Color: white
  static const displayLarge = TextStyle(
    fontSize: 28,
    fontFamily: fontFamily,
    color: PinballColors.white,
  );

  /// Font size: 24 | Color: white
  static const displayMedium = TextStyle(
    fontSize: 24,
    fontFamily: fontFamily,
    color: PinballColors.white,
  );

  /// Font size: 20 | Color: darkBlue
  static const displaySmall = TextStyle(
    color: PinballColors.darkBlue,
    fontSize: 20,
    fontFamily: fontFamily,
    fontWeight: FontWeight.bold,
  );

  /// Font size: 16 | Color: white
  static const headlineMedium = TextStyle(
    color: PinballColors.white,
    fontSize: 16,
    fontFamily: fontFamily,
  );

  /// Font size: 14 | Color: white
  static const headlineSmall = TextStyle(
    color: PinballColors.white,
    fontSize: 14,
    fontFamily: fontFamily,
  );

  /// Font size: 12 | Color: white
  static const titleMedium = TextStyle(
    fontSize: 12,
    fontFamily: fontFamily,
    color: PinballColors.yellow,
  );
}

import 'package:dashbook/dashbook.dart';
import 'package:flutter/material.dart';
import 'package:pinball_components/pinball_components.dart';
import 'package:sandbox/stories/stories.dart';

void main() {
  final dashbook = Dashbook(
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: PinballFonts.lineSeedJp,
      fontFamilyFallback: const [],
    ),
  );

  addBallStories(dashbook);
  addLayerStories(dashbook);
  addEffectsStories(dashbook);
  addErrorComponentStories(dashbook);
  addFlutterForestStories(dashbook);
  addSparkyScorchStories(dashbook);
  addAndroidAcresStories(dashbook);
  addDinoDesertStories(dashbook);
  addBottomGroupStories(dashbook);
  addPlungerStories(dashbook);
  addBoundariesStories(dashbook);
  addGoogleWordStories(dashbook);
  addLaunchRampStories(dashbook);
  addScoreStories(dashbook);
  addMultiballStories(dashbook);
  addMultipliersStories(dashbook);
  addArrowIconStories(dashbook);

  runApp(dashbook);
}

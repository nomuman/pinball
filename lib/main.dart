import 'dart:async';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaderboard_repository/leaderboard_repository.dart';
import 'package:pinball/app/app.dart';
import 'package:pinball/bootstrap.dart';
import 'package:pinball/session_leaderboard.dart';
import 'package:pinball/web_config.dart';
import 'package:pinball/web_startup.dart';
import 'package:pinball_audio/pinball_audio.dart';
import 'package:platform_helper/platform_helper.dart';
import 'package:share_repository/share_repository.dart';

Future<App> bootstrap(FirebaseOptions options) async {
  await Firebase.initializeApp(options: options);
  final leaderboardRepository =
      LeaderboardRepository(FirebaseFirestore.instance);
  final shareRepository = ShareRepository(appUrl: shareUrl(Uri.base));
  final authenticationRepository =
      AuthenticationRepository(FirebaseAuth.instance);
  final pinballAudioPlayer = PinballAudioPlayer();
  final platformHelper = PlatformHelper();
  await authenticationRepository.authenticateAnonymously();
  return App(
    authenticationRepository: authenticationRepository,
    leaderboardRepository: leaderboardRepository,
    shareRepository: shareRepository,
    pinballAudioPlayer: pinballAudioPlayer,
    platformHelper: platformHelper,
  );
}

Widget localSession() {
  return App(
    leaderboardRepository: SessionLeaderboard(),
    shareRepository: ShareRepository(appUrl: shareUrl(Uri.base)),
    pinballAudioPlayer: PinballAudioPlayer(),
    platformHelper: PlatformHelper(),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  runApp(
    const WebStartup(
      config: WebConfig(),
      start: bootstrap,
      local: localSession,
    ),
  );
}

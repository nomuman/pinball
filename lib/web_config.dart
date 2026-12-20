import 'package:firebase_core/firebase_core.dart';

class WebConfig {
  const WebConfig({
    this.apiKey = const String.fromEnvironment('FIREBASE_API_KEY'),
    this.appId = const String.fromEnvironment('FIREBASE_APP_ID'),
    this.messagingSenderId =
        const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    this.projectId = const String.fromEnvironment('FIREBASE_PROJECT_ID'),
  });

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;

  FirebaseOptions? get options {
    if ([apiKey, appId, messagingSenderId, projectId]
        .any((s) => s.trim().isEmpty)) {
      return null;
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
    );
  }
}

String shareUrl(Uri page) => Uri(
      scheme: page.scheme,
      host: page.host,
      port: page.hasPort ? page.port : null,
      path: page.path,
    ).toString();

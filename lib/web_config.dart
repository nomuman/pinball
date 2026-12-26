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

  List<String> get missingKeys => [
        if (apiKey.trim().isEmpty) 'FIREBASE_API_KEY',
        if (appId.trim().isEmpty) 'FIREBASE_APP_ID',
        if (messagingSenderId.trim().isEmpty) 'FIREBASE_MESSAGING_SENDER_ID',
        if (projectId.trim().isEmpty) 'FIREBASE_PROJECT_ID',
      ];

  FirebaseOptions? get options {
    if (missingKeys.isNotEmpty) {
      return null;
    }
    return FirebaseOptions(
      apiKey: apiKey.trim(),
      appId: appId.trim(),
      messagingSenderId: messagingSenderId.trim(),
      projectId: projectId.trim(),
    );
  }
}

String shareUrl(Uri page) => Uri(
      scheme: page.scheme,
      host: page.host,
      port: page.hasPort ? page.port : null,
      path: page.path,
    ).toString();

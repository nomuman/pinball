import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinball/web_config.dart';

void main() {
  test('unconfigured builds supply no Firebase options', () {
    expect(const WebConfig().options, isNull);
    expect(const WebConfig().missingKeys, hasLength(4));
    expect(const WebConfig(projectId: 'demo').options, isNull);
  });

  test('only unset or blank fields appear in the setup guide', () {
    const config = WebConfig(
      apiKey: 'test-key',
      projectId: 'demo',
      appId: ' ',
    );
    expect(config.options, isNull);
    expect(
      config.missingKeys,
      ['FIREBASE_APP_ID', 'FIREBASE_MESSAGING_SENDER_ID'],
    );
  });

  test('all required values are passed to FlutterFire', () {
    const config = WebConfig(
      projectId: 'demo',
      appId: 'demo-app',
      apiKey: 'demo-key',
      messagingSenderId: 'demo-sender',
    );
    expect(config.missingKeys, isEmpty);
    final options = config.options!;
    expect(options.apiKey, 'demo-key');
    expect(options.appId, 'demo-app');
    expect(options.messagingSenderId, 'demo-sender');
    expect(options.projectId, 'demo');
  });

  test('surrounding whitespace is removed from copied Firebase settings', () {
    const config = WebConfig(
      projectId: ' demo ',
      appId: 'demo-app\n',
      apiKey: '\tdemo-key',
      messagingSenderId: ' demo-sender\r\n',
    );
    expect(config.missingKeys, isEmpty);
    final options = config.options!;
    expect(options.projectId, 'demo');
    expect(options.appId, 'demo-app');
    expect(options.apiKey, 'demo-key');
    expect(options.messagingSenderId, 'demo-sender');
  });

  test('the web entry point loads only the Flutter bootstrap script', () {
    final html = File('web/index.html').readAsStringSync();
    expect(RegExp('<script').allMatches(html), hasLength(1));
    expect(html, contains('src="flutter_bootstrap.js"'));
    expect(html, isNot(contains('firebasestorage.googleapis.com')));
    expect(html, isNot(contains('google-analytics.com')));
    expect(html, isNot(contains('googletagmanager.com')));
  });

  test('share links keep the app path and discard query and fragment', () {
    expect(
      shareUrl(Uri.parse('http://localhost:8000/?ref=local#score')),
      'http://localhost:8000/',
    );
    expect(
      shareUrl(Uri.parse('https://example.org/game/?ref=local#score')),
      'https://example.org/game/',
    );
  });
}

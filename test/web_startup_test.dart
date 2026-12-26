import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinball/web_config.dart';
import 'package:pinball/web_startup.dart';

void main() {
  const config = WebConfig(
    apiKey: 'demo-key',
    appId: 'demo-app',
    projectId: 'demo',
    messagingSenderId: 'demo-sender',
  );

  testWidgets('starts a local session without signing in', (tester) async {
    var starts = 0;
    await tester.pumpWidget(
      WebStartup(
        config: const WebConfig(),
        start: (_) async => throw StateError('Unexpected sign in'),
        local: () {
          starts++;
          return const SizedBox(key: Key('session'));
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(starts, 0);
    expect(find.textContaining('until you reload'), findsOneWidget);
    await tester.tap(find.text('Play locally'));
    await tester.pumpAndSettle();
    expect(starts, 1);
    expect(find.byKey(const Key('session')), findsOneWidget);
  });

  for (final fails in const [true, false]) {
    testWidgets('late Firebase response keeps local session (fails: $fails)',
        (tester) async {
      final connection = Completer<Widget>();
      var starts = 0;
      await tester.pumpWidget(
        WebStartup(
          config: config,
          start: (_) => connection.future,
          local: () {
            starts++;
            return const SizedBox(key: Key('local'));
          },
        ),
      );
      await tester.pump();
      expect(find.textContaining('Connecting'), findsOneWidget);
      expect(find.textContaining('until you reload'), findsOneWidget);
      expect(find.textContaining('sign-in may'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      await tester.tap(find.text('Play locally'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('local')), findsOneWidget);
      if (fails) {
        connection.completeError(StateError('late failure'));
      } else {
        connection.complete(const SizedBox(key: Key('online')));
      }
      await tester.pumpAndSettle();
      expect(starts, 1);
      expect(find.byKey(const Key('local')), findsOneWidget);
      expect(find.byKey(const Key('online')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a retry cannot replace a local session', (tester) async {
    final first = Completer<Widget>();
    final retry = Completer<Widget>();
    var starts = 0;
    await tester.pumpWidget(
      WebStartup(
        config: config,
        start: (_) => ++starts == 1 ? first.future : retry.future,
        local: () => const SizedBox(key: Key('local')),
      ),
    );
    await tester.pump();
    first.completeError(StateError('connection failed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(starts, 2);
    expect(find.textContaining('Connecting'), findsOneWidget);
    await tester.tap(find.text('Play locally'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('local')), findsOneWidget);
    retry.complete(const SizedBox(key: Key('online')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('local')), findsOneWidget);
    expect(find.byKey(const Key('online')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists only missing fields and never attempts sign in',
      (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 520);
    final device = tester.binding.platformDispatcher
      ..localesTestValue = const [Locale('ja')]
      ..textScaleFactorTestValue = 2;
    addTearDown(() {
      device
        ..clearLocalesTestValue()
        ..clearTextScaleFactorTestValue();
      tester.view
        ..resetDevicePixelRatio()
        ..resetPhysicalSize();
    });
    var starts = 0;
    await tester.pumpWidget(
      WebStartup(
        config: const WebConfig(apiKey: 'private-value'),
        start: (_) async {
          starts++;
          return const SizedBox();
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(starts, 0);
    expect(find.textContaining('Firebase の設定'), findsOneWidget);
    expect(find.textContaining('FIREBASE_APP_ID'), findsOneWidget);
    expect(find.textContaining('FIREBASE_MESSAGING_SENDER_ID'), findsOneWidget);
    expect(find.textContaining('FIREBASE_API_KEY'), findsNothing);
    expect(find.textContaining('private-value'), findsNothing);
    const family = 'packages/pinball_ui/LINE Seed JP';
    final copy = tester.widgetList<SelectableText>(find.byType(SelectableText));
    expect(copy, isNotEmpty);
    for (final text in copy) {
      expect(text.style!.fontFamily, family);
    }
    final command = find.textContaining('--dart-define-from-file=');
    await tester.ensureVisible(command);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(command).dy, lessThan(520));
    expect(tester.takeException(), isNull);
  });

  testWidgets('copies the restart command without any configuration values',
      (tester) async {
    String? copied;
    var denied = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          if (denied) throw PlatformException(code: 'denied');
          final data = call.arguments as Map<Object?, Object?>;
          copied = data['text'] as String?;
        }
        return null;
      },
    );
    await tester.pumpWidget(
      WebStartup(
        config: const WebConfig(projectId: 'private-value'),
        start: (_) async => const SizedBox(),
      ),
    );
    await tester.pumpAndSettle();
    final copy = find.text('Copy command');
    await tester.ensureVisible(copy);
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(
      copied,
      'flutter run -d chrome --dart-define-from-file=firebase.local.json',
    );
    expect(find.text('Copied'), findsOneWidget);
    denied = true;
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(find.textContaining('Select the command'), findsOneWidget);
    expect(find.textContaining('private-value'), findsNothing);
  });

  testWidgets('a failed start can be retried without displaying error data',
      (tester) async {
    final first = Completer<Widget>();
    final retry = Completer<Widget>();
    var starts = 0;
    await tester.pumpWidget(
      WebStartup(
        config: config,
        start: (options) {
          expect(options.projectId, 'demo');
          starts++;
          return starts == 1 ? first.future : retry.future;
        },
      ),
    );
    await tester.pump();
    expect(find.textContaining('Connecting'), findsOneWidget);
    first.completeError(
      FirebaseException(plugin: 'demo', message: 'private-value'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('private-value'), findsNothing);
    expect(starts, 1);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(starts, 2);
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('Connecting'), findsOneWidget);
    retry.complete(const SizedBox(key: Key('ready')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ready')), findsOneWidget);
  });
}

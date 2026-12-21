import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pinball/web_config.dart';

class WebStartup extends StatefulWidget {
  const WebStartup({required this.config, required this.start, super.key});

  final WebConfig config;
  final Future<Widget> Function(FirebaseOptions) start;

  @override
  State<WebStartup> createState() => _WebStartupState();
}

class _WebStartupState extends State<WebStartup> {
  static const _command =
      'flutter run -d chrome --dart-define-from-file=firebase.local.json';
  bool? _copied;
  late final _options = widget.config.options;
  late Future<Widget>? _app = _options == null ? null : widget.start(_options);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _app,
      builder: (context, result) {
        if (result.hasData) return result.requireData;
        final failed =
            result.hasError && result.connectionState == ConnectionState.done;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en'), Locale('ja')],
          home: Builder(
            builder: (context) => _guide(context, failed),
          ),
        );
      },
    );
  }

  Widget _guide(BuildContext context, bool failed) {
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    return Material(
      color: const Color(0xff142134),
      textStyle: const TextStyle(
        fontSize: 16,
        height: 1.55,
        color: Color(0xffe4edf6),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _content(ja, failed),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(const ClipboardData(text: _command));
      if (mounted) setState(() => _copied = true);
    } on PlatformException {
      if (mounted) setState(() => _copied = false);
    }
  }

  Widget _content(bool ja, bool failed) {
    if (_app != null && !failed) {
      return Text(ja ? 'Firebase に接続中…' : 'Connecting to Firebase…');
    }
    const code = TextStyle(
      fontFamily: 'monospace',
      fontSize: 14,
      color: Color(0xffa4e8ff),
      height: 1.6,
    );
    final heading = failed
        ? (ja ? '接続できませんでした' : 'Connection failed')
        : (ja ? 'Firebase の設定' : 'Finish Firebase setup');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('I/O Pinball', style: code),
        const SizedBox(height: 12),
        Text(
          heading,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        if (failed) ...[
          Text(
            ja
                ? '通信環境を確認してください。開発者は接続先の設定と匿名ログインの有効化も確認してください。'
                : 'Check your connection. If you run this build, '
                    'verify the Firebase project and enable anonymous sign-in.',
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xffa4e8ff),
              foregroundColor: const Color(0xff142134),
              minimumSize: const Size(100, 48),
            ),
            onPressed: () {
              final next = widget.start(_options!);
              setState(() {
                _app = next;
              });
            },
            child: Text(ja ? '再試行' : 'Try again'),
          ),
        ] else ...[
          Text(
            ja
                ? 'firebase.local.json の未設定項目'
                : 'Add these missing fields to firebase.local.json.',
          ),
          const SizedBox(height: 12),
          SelectableText(widget.config.missingKeys.join('\n'), style: code),
          const SizedBox(height: 24),
          Text(
            ja
                ? '初回の手順は README にあります。\n保存後にこのコマンドで起動します。'
                : 'For a new project, follow the web setup in the README. '
                    'Save the file and start again with this command.',
          ),
          const SizedBox(height: 12),
          const SelectableText(_command, style: code),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 8,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: code.color,
                  side: const BorderSide(color: Color(0xff86b6cf)),
                  minimumSize: const Size(100, 48),
                ),
                onPressed: _copy,
                child: Text(ja ? 'コマンドをコピー' : 'Copy command'),
              ),
              if (_copied != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _copied!
                        ? (ja ? 'コピーしました' : 'Copied')
                        : (ja
                            ? 'コマンドを選んでコピーできます。'
                            : 'Select the command and copy it manually.'),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

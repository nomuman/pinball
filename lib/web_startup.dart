import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pinball/web_config.dart';
import 'package:pinball_ui/pinball_ui.dart';

class WebStartup extends StatefulWidget {
  const WebStartup({
    required this.config,
    required this.start,
    this.local,
    super.key,
  });

  final Widget Function()? local;

  final WebConfig config;
  final Future<Widget> Function(FirebaseOptions) start;

  @override
  State<WebStartup> createState() => _WebStartupState();
}

class _WebStartupState extends State<WebStartup> {
  static const _command =
      'flutter run -d chrome --dart-define-from-file=firebase.local.json';
  bool? _copied;
  Widget? _session;
  late final _options = widget.config.options;
  late Future<Widget>? _app = _options == null ? null : widget.start(_options);

  @override
  Widget build(BuildContext context) {
    if (_session != null) return _session!;
    return FutureBuilder<Widget>(
      future: _app,
      builder: (context, result) {
        if (result.hasData) return result.requireData;
        final failed =
            result.hasError && result.connectionState == ConnectionState.done;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: PinballTextStyle.fontFamily,
            fontFamilyFallback: const [],
          ),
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
        fontFamily: PinballTextStyle.fontFamily,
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

  List<Widget> _localChoice(bool ja, {bool waiting = false}) {
    return [
      const SizedBox(height: 12),
      Text(
        ja
            ? 'スコアはこのタブだけに残り、再読み込みで消えます。'
            : 'Scores stay in this tab until you reload.',
      ),
      if (waiting)
        Text(
          ja
              ? '匿名ログインは続く場合があります。得点は送信しません。'
              : 'Anonymous sign-in may continue. Local scores stay here.',
        ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: () {
          if (_session != null) return;
          final session = widget.local!();
          setState(() => _session = session);
        },
        child: Text(ja ? 'この端末で遊ぶ' : 'Play locally'),
      ),
    ];
  }

  Widget _content(bool ja, bool failed) {
    if (_app != null && !failed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(ja ? 'Firebase に接続中…' : 'Connecting to Firebase…'),
          if (widget.local != null) ..._localChoice(ja, waiting: true),
        ],
      );
    }
    const code = TextStyle(
      fontFamily: PinballTextStyle.fontFamily,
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
        if (widget.local != null) ...[
          ..._localChoice(ja),
          const Divider(height: 32),
        ],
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
                ? '通信状況と Firebase の接続先、匿名ログインの設定を確認してください。'
                : 'Check your network, Firebase and anonymous sign-in.',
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
                : 'Missing in firebase.local.json',
          ),
          const SizedBox(height: 12),
          SelectableText(widget.config.missingKeys.join('\n'), style: code),
          const SizedBox(height: 24),
          Text(
            ja
                ? '保存後に再起動（初回は README を参照）'
                : 'Restart after saving. See README for setup.',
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
                        : (ja ? 'コマンドを選んでコピー' : 'Select the command to copy.'),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

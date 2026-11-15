# I/O Pinball / nomuman fork

FlutterとFirebaseで作られたGoogle I/O 2022向けピンボールゲームのフォークです。上流は [flutter-team-archive/pinball](https://github.com/flutter-team-archive/pinball) で、元のゲームはGoogleとVery Good Venturesが開発しました。

このREADMEでは現在のコード構成と起動方法を説明しています。ゲーム本体をnomumanの独自作品として紹介するものではありません。

![I/O Pinball](art/readme_header.png)

## 含まれるもの

- FlutterとFlame・Forge2Dを使ったゲーム画面、キャラクター、演出
- Firebase匿名認証とランキング用のデータ処理
- オーディオ、テーマ、UI、ゲーム部品などのパッケージ
- ユニットテスト・ウィジェットテストと翻訳リソース

上流の公開デモは [pinball.flutter.dev](https://pinball.flutter.dev) にあります。このフォークのデプロイ先ではありません。

## フォークの変更履歴

このリポジトリには上流から引き継いだコードとテストが含まれます。独自の追加機能や改善効果を、このREADMEで検証済みとして主張していません。履歴は [コミット一覧](https://github.com/nomuman/pinball/commits/main/) で確認できます。

## ローカルで起動する

Flutter SDKとWeb向けの開発環境が必要です。現在の `pubspec.yaml` はDart SDK `^3.4.3` を指定しています。

自分のFirebase開発用プロジェクトを用意し、匿名認証とFirestoreを設定してください。[Firestoreルール](firestore.rules) を確認し、FlutterFire CLIで `lib/firebase_options.dart` を自分のプロジェクト用に設定します。リポジトリに残る既存の接続設定を、自分の開発用環境として使わないでください。

```sh
flutter pub get
flutter run -d chrome
```

設定の手順は [FirebaseのFlutter向け資料](https://firebase.google.com/docs/flutter/setup?platform=web) を参照してください。

## テストと確認範囲

```sh
flutter test --coverage --test-randomize-ordering-seed random
```

このコマンドはルートのテストを対象にします。各パッケージにもテストがあり、構成は [.github/workflows](.github/workflows) にあります。

今回のREADME更新ではコード、依存関係、テストの配置を照合しました。現在のFlutterでのビルド、ゲームの実行、Firebaseとの接続、テストの再実行は行っていません。

## コードと翻訳

| 場所 | 内容 |
|---|---|
| [lib](lib) | アプリとゲーム画面 |
| [packages](packages) | ゲーム部品、音声、認証、ランキングなど |
| [test](test) | アプリのテスト |
| [lib/l10n/arb](lib/l10n/arb) | ARB形式の翻訳リソース |

翻訳の追加は [Flutterの国際化ガイド](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization) を参照してください。

## ライセンス

[MIT](LICENSE)。Very Good Venturesの著作権表示を引き継いでいます。

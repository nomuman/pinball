# I/O Pinball · nomuman fork

Google と Very Good Ventures が Google I/O 2022 向けに制作した [I/O Pinball](https://github.com/flutter-team-archive/pinball) のフォークです。同じ端末を交代で使って、上位10人を競えます。

**Pass the keyboard.** With Flutter 3.22.2 and Chrome, run the two commands below and choose **Play locally**. No Firebase project needed. The first player keeps their place on a tie. Reload to clear this tab’s scores. If Firebase takes too long, choose **Play locally** while connecting. A late response cannot replace the local table. Anonymous sign-in may still complete.

![I/O Pinball](art/readme_header.png)

## ひとつのキーボードで遊ぶ

Flutter 3.22.2 と Chrome を用意します。

```sh
flutter pub get --enforce-lockfile
flutter run -d chrome
```

「この端末で遊ぶ」を押して、1人ずつ交代します。得点はこのタブの中だけ。10位と同点なら先に入った人が残ります。再読み込みで全員の記録が消えます。Firebase の設定が揃っているビルドは従来どおり接続を試みます。接続待ちや通信エラーの間も「この端末で遊ぶ」を選べます。後から接続できても途中でランキングは切り替わりません。開始済みの匿名ログインは続く場合がありますが、端末内の得点は送信しません。

## このフォークで変えたところ

- **Web の起動**　上流のアクセス解析タグと旧 Firebase SDK を外し、接続設定を [Flutter 側](lib/web_config.dart) にまとめました。[起動画面](lib/web_startup.dart)には未設定の項目名だけを表示します。
- **ランキング**　表示時と得点登録の判定時に [上位10件](packages/leaderboard_repository/lib/src/leaderboard_repository.dart) だけを取得します。[Firestore のルール](firestore.rules) は匿名認証済みの利用者に、英大文字3字のイニシャル、正の整数の得点、キャラクターの3項目だけの登録を許可します。
- **共有**　共有先は現在のページです。URL に付いたクエリとフラグメントは取り除きます。

## オンラインのランキングを使う

別の端末と順位を共有するときは、開発専用の [Firebase プロジェクト](https://firebase.google.com/docs/flutter/setup?platform=web) を使います。

1. Web アプリを登録し、Authentication で匿名ログインを有効にします。
2. Cloud Firestore に `prohibitedInitials/list` ドキュメントを作ります。`prohibitedInitials` フィールドは配列で、禁止する文字列がなければ空配列にします。登録時にルールから参照します。
3. 開発用データベースに [firestore.rules](firestore.rules) を適用します。イニシャルと得点は他のプレイヤーも読めるので、テスト用の文字列を使ってください。得点はクライアントから受け取ります。サーバー側でプレイ内容を検証する仕組みはありません。
4. `cp firebase.local.example.json firebase.local.json` を実行し、Web アプリの `apiKey`、`appId`、`messagingSenderId`、`projectId` を対応する欄に記入します。

```sh
flutter run -d chrome --dart-define-from-file=firebase.local.json
```

- 同じ案内が出たら、画面に出ている項目名と [設定ファイルの例](firebase.local.example.json) を照合します。画面で「コマンドをコピー」を押し、設定を保存してからアプリを止め、コピーしたコマンドを実行します。
- 接続に失敗したら、通信環境、接続先のプロジェクト、匿名ログインの設定を確認します。ビルド時の設定を変えていなければ「再試行」で接続し直せます。

`firebase.local.json` は Git の管理対象外ですが、値はビルドに含まれます。サービスアカウントの秘密鍵やパスワードは入れないでください。ゲーム素材はリポジトリ内にあり、[Storage のルール](storage.rules) でクライアントの読み書きを禁止しています。

## コードを読む

| 調べたいこと | 入口 |
|---|---|
| ゲームの状態と描画 | [lib/game](lib/game) と [pinball_flame](packages/pinball_flame) |
| 円弧や曲線の座標 | [geometry](packages/geometry) |
| 音楽と効果音 | [pinball_audio](packages/pinball_audio) |
| ボタンやテーマ | [pinball_ui](packages/pinball_ui) と [pinball_theme](packages/pinball_theme) |
| 端末の種類と共有リンク | [platform_helper](packages/platform_helper) と [share_repository](packages/share_repository) |
| ボールや盤面の構成 | [pinball_components](packages/pinball_components) |
| 認証と得点の保存 | [authentication_repository](packages/authentication_repository) と [leaderboard_repository](packages/leaderboard_repository) |
| 文言と翻訳 | [lib/l10n/arb](lib/l10n/arb) |

## ランキングの整理

得点を登録すると、[Cloud Functions](functions/index.js) は得点順で11位以下のデータを削除します。Flutterだけで試す場合はこの関数の配信は不要です。

Node.js 22、JDK 25 以上、Firebase CLI 16 を用意します。次のテストは手元の Firestore エミュレーターに12件のスコアを登録し、同じ通知を2回処理しても上位10件だけが残るか確かめます。

```sh
npm --prefix functions ci
firebase emulators:exec --config firebase.test.json --only firestore --project demo-pinball-tests 'npm --prefix functions run test:emulator'
```

## 動作確認

ルートに加えて、[コンポーネントの確認用アプリ](packages/pinball_components/sandbox/)とランキング用パッケージの依存関係も準備します。

```sh
flutter pub get --enforce-lockfile
(cd packages/pinball_components/sandbox && flutter pub get --enforce-lockfile)
(cd packages/leaderboard_repository && flutter pub get)
flutter analyze
flutter test --coverage
(cd packages/leaderboard_repository && flutter test)
(cd packages/pinball_components && flutter pub get && flutter test)
flutter build web --web-renderer html
```

[CI](.github/workflows/main.yaml) はアプリ本体と変更したパッケージをテストします。画像の差分はテストと同じ階層の `failures/` に出ます。[Apple シリコンでの画像比較](packages/pinball_components/README.md#画像比較)

[MIT License](LICENSE) · Very Good Ventures

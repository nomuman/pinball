# authentication_repository

[匿名ログイン](lib/src/authentication_repository.dart)は、Firebaseの認証に失敗すると例外とスタックトレースを `AuthenticationException` にまとめて呼び出し元へ返します。

[認証テスト](test/src/authentication_repository_test.dart)ではFirebaseの代わりにテスト用の応答を使います。[起動時の案内と再試行](../../lib/web_startup.dart)はアプリ側にあります。

[MIT License](../../LICENSE) · Very Good Ventures

# leaderboard_repository

[得点の登録](lib/src/leaderboard_repository.dart)では、得点順に最大10件を取得します。空きがあれば登録し、10件ある場合は10位を上回った得点だけを書き込みます。

[登録のテスト](test/src/leaderboard_repository_test.dart)と、[Firestoreへの書き込み条件](../../firestore.rules)を確認できます。11位以下のデータの整理は[サーバー側](../../functions/index.js)で行います。

[MIT License](../../LICENSE) · Very Good Ventures

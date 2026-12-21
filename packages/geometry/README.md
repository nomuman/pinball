# geometry

[円弧、楕円、ベジエ曲線](lib/src/geometry.dart)を点の列に変換します。円弧の角度はラジアンです。

| 入力 | 例 |
| --- | --- |
| 円弧と楕円の `precision` | `50` なら50点。2未満は受け付けません。 |
| ベジエ曲線の `step` | `0.5` なら始点、中間、終点の3点。0では先に進めないためエラーになります。 |

[境界値のテスト](test/src/geometry_test.dart)は、このディレクトリで `flutter pub get` と `flutter test` を順に実行すると確認できます。

[MIT License](../../LICENSE) · Very Good Ventures

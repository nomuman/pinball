# pinball_components

[部品の一覧](lib/src/components/components.dart)から個別の実装を開けます。1つだけブラウザで確認するには[確認用アプリ](sandbox/README.md)を使います。

[描画のテスト例](test/src/components/rocket_test.dart)は、必要な画像を読み込んで表示し、保存済みの基準画像と比べます。差が出たときの確認方法は[アプリのテスト手順](../../README.md#動作確認)にあります。

## 画像比較

Linux の [Flutter 3.22.2](../../.github/workflows/main.yaml) で基準画像を管理します。Apple シリコンで描画が異なる26枚は、基準 PNG と実行 PNG の組が[記録した値](test/src/components/macos_arm64.json)に一致した場合も合格です。どちらかが変われば通常の画像比較に戻ります。

意図した変更は Linux で基準画像を更新し、Mac で `failures/` の差分を確認してから、該当する値だけを `cat 基準画像.png 実行画像_testImage.png | shasum -a 256` で計算し直します。

[MIT License](../../LICENSE) · Very Good Ventures

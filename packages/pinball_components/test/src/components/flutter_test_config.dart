import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (Abi.current() == Abi.macosArm64 && comparator is LocalFileComparator) {
    goldenFileComparator = _MacGoldens(comparator.basedir.resolve('test.dart'));
  }
  await testMain();
}

class _MacGoldens extends LocalFileComparator {
  _MacGoldens(super.testFile);

  static final _manifest = File('test/src/components/macos_arm64.json');
  static final _fingerprints =
      (jsonDecode(_manifest.readAsStringSync()) as Map<String, dynamic>).map(
    (key, value) =>
        MapEntry(_manifest.absolute.uri.resolve(key), value as String),
  );

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final expected = _fingerprints[basedir.resolveUri(golden)];
    if (expected != null) {
      final reference = await getGoldenBytes(golden);
      final pair = sha256.convert([...reference, ...imageBytes]);
      if (pair.toString() == expected) return true;
    }
    return super.compare(imageBytes, golden);
  }
}

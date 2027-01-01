import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';

final relativePath = Directory('assets').existsSync() ? '.' : '${Directory.current.path}/forui_lucide';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final lucide = FontLoader('packages/forui_lucide/ForuiLucideIcons')
    ..addFont(File('$relativePath/assets/lucide.ttf').readAsBytes().then(ByteData.sublistView));
  await lucide.load();

  // LocalFileComparator only uses the URI to derive the directory where the golden images are placed.
  goldenFileComparator = LocalFileComparator(.parse('$relativePath/test/golden/${Platform.operatingSystem}/test.dart'));

  await testMain();
}

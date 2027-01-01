// ignore_for_file: non_const_argument_for_const_parameter

@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'flutter_test_config.dart';

const _columns = 50;
const _size = 32.0;

final _icon = RegExp(r'static const \w+ = IconData\(\s*(\d+)');

// Reconstructed from the generated file rather than referencing the consts so the golden always covers every icon.
List<IconData> parseIcons() => [
  for (final match in _icon.allMatches(File('$relativePath/lib/src/assets.g.dart').readAsStringSync()))
    IconData(int.parse(match.group(1)!), fontFamily: 'ForuiLucideIcons', fontPackage: 'forui_lucide'),
];

void main() {
  testWidgets('atlas', (tester) async {
    final icons = parseIcons();
    expect(icons.length, 2536);

    tester.view.physicalSize = Size(_columns * _size, (icons.length / _columns).ceil() * _size);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: .ltr,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Wrap(
            children: [for (final icon in icons) Icon(icon, size: _size, color: const Color(0xFF000000))],
          ),
        ),
      ),
    );

    await expectLater(find.byType(ColoredBox), matchesGoldenFile('atlas.png'));
  });
}

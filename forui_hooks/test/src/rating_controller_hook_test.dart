import 'package:flutter/widgets.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';

import 'package:forui_hooks/forui_hooks.dart';

void main() {
  testWidgets('useFRatingController', (tester) async {
    late FRatingController controller;

    Widget app() => HookBuilder(
      builder: (context) {
        controller = useFRatingController(value: 2.5, max: 3, divisions: 2);
        return Container();
      },
    );

    await tester.pumpWidget(app());

    expect(controller.value, 2.5);
    expect(controller.max, 3);
    expect(controller.divisions, 2);

    final initial = controller..value = 1;
    await tester.pumpWidget(app());

    expect(controller, same(initial));
    expect(controller.value, 1);

    await tester.pumpWidget(const SizedBox());

    expect(() => initial.addListener(() {}), throwsFlutterError);
  });
}

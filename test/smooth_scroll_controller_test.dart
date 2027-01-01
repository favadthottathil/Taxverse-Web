import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taxverse_portfolio/core/scroll_behavior.dart';
import 'package:taxverse_portfolio/core/smooth_scroll_controller.dart';

void main() {
  Future<SmoothScrollController> pumpPage(
    WidgetTester tester, {
    bool reducedMotion = false,
  }) async {
    final controller = SmoothScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reducedMotion),
          child: child!,
        ),
        home: SingleChildScrollView(
          controller: controller,
          child: const SizedBox(height: 5000, width: 800),
        ),
      ),
    );
    return controller;
  }

  Future<void> scroll(
    WidgetTester tester,
    double delta, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) => tester.sendEventToBinding(
    PointerScrollEvent(
      kind: kind,
      position: const Offset(400, 300),
      scrollDelta: Offset(0, delta),
    ),
  );

  testWidgets('mouse wheel glides to the target', (tester) async {
    final controller = await pumpPage(tester);
    await scroll(tester, 100);
    await tester.pump();
    expect(controller.offset, 0);
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.offset, inExclusiveRange(0, 100));
    await tester.pumpAndSettle();
    expect(controller.offset, closeTo(100, 0.5));
  });

  testWidgets('quick notches add up and can reverse', (tester) async {
    final controller = await pumpPage(tester);
    for (var i = 0; i < 3; i++) {
      await scroll(tester, 100);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(controller.offset, closeTo(300, 0.5));

    await scroll(tester, -100);
    await tester.pumpAndSettle();
    expect(controller.offset, closeTo(200, 0.5));
  });

  testWidgets('stops at the edges', (tester) async {
    final controller = await pumpPage(tester);
    await scroll(tester, 99999);
    await tester.pumpAndSettle();
    expect(controller.offset, controller.position.maxScrollExtent);
  });

  testWidgets('trackpad and reduced motion scroll immediately', (tester) async {
    var controller = await pumpPage(tester);
    await scroll(tester, 100, kind: PointerDeviceKind.trackpad);
    expect(controller.offset, 100);

    await tester.pumpWidget(const SizedBox());
    controller = await pumpPage(tester, reducedMotion: true);
    await scroll(tester, 100);
    expect(controller.offset, 100);
  });
}

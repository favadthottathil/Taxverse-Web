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

  // Timestamps matter: they separate one scroll gesture from the next.
  var clock = Duration.zero;
  Future<void> scroll(
    WidgetTester tester,
    double delta, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int afterMs = 1000,
  }) {
    clock += Duration(milliseconds: afterMs);
    return tester.sendEventToBinding(
      PointerScrollEvent(
        timeStamp: clock,
        kind: kind,
        position: const Offset(400, 300),
        scrollDelta: Offset(0, delta),
      ),
    );
  }

  testWidgets('mouse wheel glides to the target', (tester) async {
    final controller = await pumpPage(tester);
    await scroll(tester, 100);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.offset, inExclusiveRange(0, 100));
    await tester.pumpAndSettle();
    expect(controller.offset, 100);
  });

  testWidgets('a fast wheel keeps moving while notches keep coming', (
    tester,
  ) async {
    final controller = await pumpPage(tester);
    var previous = 0.0;
    for (var i = 0; i < 20; i++) {
      await scroll(tester, 100, afterMs: 16);
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.offset, greaterThan(previous));
      previous = controller.offset;
    }
    expect(controller.offset, greaterThan(1500));
    await tester.pumpAndSettle();
    expect(controller.offset, 2000);

    await scroll(tester, -100);
    await tester.pumpAndSettle();
    expect(controller.offset, 1900);
  });

  testWidgets('a trackpad reported as a mouse scrolls 1:1', (tester) async {
    final controller = await pumpPage(tester);
    var sent = 0.0;
    // Gentle start, then a flick with deltas as large as a wheel notch.
    for (final delta in [2.0, 9.0, 31.0, 64.0, 100.0, 100.0, 87.0, 40.0, 6.0]) {
      await scroll(tester, delta, afterMs: 16);
      sent += delta;
      expect(controller.offset, sent);
      await tester.pump(const Duration(milliseconds: 16));
    }
  });

  testWidgets('a trackpad gesture starting fast turns 1:1', (tester) async {
    final controller = await pumpPage(tester);
    await scroll(tester, 48);
    await tester.pump(const Duration(milliseconds: 16));
    await scroll(tester, 63, afterMs: 16);
    final offset = controller.offset;
    await scroll(tester, 55, afterMs: 16);
    expect(controller.offset, offset + 55);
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

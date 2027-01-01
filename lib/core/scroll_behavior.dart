import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'smooth_scroll_controller.dart';

/// App-wide scrolling: bouncing physics for touch and drags, plus the hook
/// that lets [SmoothScrollController] tell a mouse wheel from a trackpad.
///
/// Physics have no effect on wheel events; pages get smooth wheel scrolling
/// by using a [SmoothScrollController].
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final result = super.buildOverscrollIndicator(context, child, details);
    final controller = details.controller;
    if (controller is! SmoothScrollController) return result;
    // Runs while the event is dispatched, before the scrollable acts on it
    // (that happens when the pointer signal is resolved, after dispatch).
    return Listener(
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) controller.lastSignalKind = event.kind;
      },
      child: result,
    );
  }
}

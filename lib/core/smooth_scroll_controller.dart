import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Scroll controller that glides to each mouse-wheel notch instead of jumping.
///
/// Flutter applies wheel deltas instantly whatever the [ScrollPhysics], so a
/// notched wheel makes the page move in visible steps. Trackpads and touch
/// already send fine-grained deltas with their own inertia, so they keep the
/// default behaviour; smoothing them too would only add lag.
///
/// [AppScrollBehavior] reports the kind of device behind each wheel event via
/// [lastSignalKind].
class SmoothScrollController extends ScrollController {
  SmoothScrollController();

  PointerDeviceKind? lastSignalKind;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmoothScrollPosition(
      owner: this,
      physics: physics,
      context: context,
      oldPosition: oldPosition,
    );
  }
}

class _SmoothScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothScrollPosition({
    required this.owner,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final SmoothScrollController owner;

  /// Critically damped: settles in roughly a quarter second, no overshoot.
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 400,
  );

  /// Where the running wheel glide is heading. Further notches add to this
  /// rather than to the current offset, so fast scrolling loses no distance.
  double? _target;
  ScrollActivity? _glide;

  bool get _reducedMotion {
    final notificationContext = context.notificationContext;
    return notificationContext != null &&
        MediaQuery.disableAnimationsOf(notificationContext);
  }

  @override
  void pointerScroll(double delta) {
    if (delta == 0.0 ||
        owner.lastSignalKind != PointerDeviceKind.mouse ||
        _reducedMotion) {
      super.pointerScroll(delta);
      return;
    }

    final gliding = _glide != null && identical(activity, _glide);
    final from = gliding ? _target! : pixels;
    final target = math.min(
      math.max(from + delta, minScrollExtent),
      maxScrollExtent,
    );
    if (target == pixels) return;

    // Carrying the velocity over keeps consecutive notches one fluid motion.
    final velocity = gliding ? activity!.velocity : 0.0;
    updateUserScrollDirection(
      delta > 0.0 ? ScrollDirection.reverse : ScrollDirection.forward,
    );
    final glide = BallisticScrollActivity(
      this,
      ScrollSpringSimulation(_spring, pixels, target, velocity),
      context.vsync,
      false,
    );
    _target = target;
    _glide = glide;
    beginActivity(glide);
  }
}

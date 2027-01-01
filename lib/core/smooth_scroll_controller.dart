import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Scroll controller that glides to each mouse-wheel notch instead of jumping.
///
/// Flutter applies wheel deltas instantly whatever the [ScrollPhysics], so a
/// notched wheel makes the page move in visible steps. Trackpads and touch
/// already send fine-grained deltas with their own inertia, so they must keep
/// the default 1:1 behaviour; smoothing them only adds lag.
///
/// [AppScrollBehavior] feeds every wheel event to [recordSignal] before the
/// scroll position handles it.
class SmoothScrollController extends ScrollController {
  SmoothScrollController();

  /// Smallest delta treated as a wheel notch. Trackpad gestures start with far
  /// smaller deltas.
  static const double _minNotch = 30;

  /// A pause this long starts a new gesture.
  static const Duration _gestureGap = Duration(milliseconds: 200);

  bool _isWheelNotch = false;
  double _notch = 0;
  Duration? _lastSignal;

  /// Decides whether the current gesture comes from a notched mouse wheel.
  ///
  /// [PointerEvent.kind] is not enough: the web engine reports many laptop
  /// trackpads (and everything in Firefox) as a mouse. So a gesture only
  /// counts as a wheel while every delta is a whole number of equal, large
  /// notches; anything else is a trackpad until the gesture ends.
  void recordSignal(PointerScrollEvent event) {
    final delta = event.scrollDelta.dy.abs();
    final last = _lastSignal;
    _lastSignal = event.timeStamp;
    if (last == null || event.timeStamp - last > _gestureGap) {
      _notch = delta;
      _isWheelNotch =
          event.kind == PointerDeviceKind.mouse && delta >= _minNotch;
    } else if (_isWheelNotch) {
      final notches = (delta / _notch).round();
      _isWheelNotch = notches >= 1 && (delta - notches * _notch).abs() <= 1;
    }
  }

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

  bool get _reducedMotion {
    final notificationContext = context.notificationContext;
    return notificationContext != null &&
        MediaQuery.disableAnimationsOf(notificationContext);
  }

  @override
  void pointerScroll(double delta) {
    if (delta == 0.0 || !owner._isWheelNotch || _reducedMotion) {
      super.pointerScroll(delta);
      return;
    }

    final current = activity;
    final glide = current is _WheelGlideActivity ? current : null;
    final target = math.min(
      math.max((glide?.target ?? pixels) + delta, minScrollExtent),
      maxScrollExtent,
    );
    updateUserScrollDirection(
      delta > 0.0 ? ScrollDirection.reverse : ScrollDirection.forward,
    );
    if (glide != null) {
      // Re-aim the running glide. Starting a new one per event would reset its
      // clock each time and freeze the page while events keep coming.
      glide.target = target;
    } else if (target != pixels) {
      beginActivity(_WheelGlideActivity(this, context.vsync, target));
    }
  }

  /// Settles the page, unless [setPixels] already replaced the glide.
  void endGlide(_WheelGlideActivity glide) {
    if (activity == glide) goBallistic(0);
  }
}

/// Eases the offset towards [target], covering a fixed share of the remaining
/// distance per unit of time, so it moves from the very first frame.
class _WheelGlideActivity extends ScrollActivity {
  _WheelGlideActivity(this._position, TickerProvider vsync, this.target)
    : super(_position) {
    _ticker = vsync.createTicker(_tick)..start();
  }

  /// Time to cover about 63% of the remaining distance.
  static const double _timeConstant = 0.05;
  static const double _firstStep = 1 / 60;

  final _SmoothScrollPosition _position;
  late final Ticker _ticker;
  double target;
  Duration? _lastTick;
  double _velocity = 0;

  void _tick(Duration elapsed) {
    final last = _lastTick;
    _lastTick = elapsed;
    final dt = last == null
        ? _firstStep
        : (elapsed - last).inMicroseconds / Duration.microsecondsPerSecond;
    if (dt <= 0) return;

    // The page can get shorter while gliding.
    final end = math.min(
      math.max(target, _position.minScrollExtent),
      _position.maxScrollExtent,
    );
    final remaining = end - _position.pixels;
    final step = remaining.abs() < 0.5
        ? remaining
        : remaining * (1 - math.exp(-dt / _timeConstant));
    _velocity = step / dt;
    _position.setPixels(_position.pixels + step);
    if (step == remaining) _position.endGlide(this);
  }

  @override
  bool get shouldIgnorePointer => false;

  @override
  bool get isScrolling => true;

  @override
  double get velocity => _velocity;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

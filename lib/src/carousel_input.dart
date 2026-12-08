part of 'merry_go_round_carousel.dart';

/// Drag, scroll-wheel, keyboard and tap handling for the carousel.
extension _CarouselInput on _MerryGoRoundCarouselState {
  void _onDragStart(DragStartDetails details) {
    _stopMotion();
    _pauseForInteraction();
    _setDragging(true);
    widget.onDragStart?.call();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final delta =
        widget.axis == Axis.horizontal ? details.delta.dx : details.delta.dy;
    _anim.value += delta / _effectiveRadius * widget.dragSensitivity;
  }

  void _onDragEnd(DragEndDetails details) {
    _setDragging(false);
    widget.onDragEnd?.call();
    final pixels = details.velocity.pixelsPerSecond;
    final velocity = (widget.axis == Axis.horizontal ? pixels.dx : pixels.dy) /
        _effectiveRadius *
        widget.dragSensitivity;

    if (!widget.snapToItem) {
      final fling = _anim
          .animateWith(FrictionSimulation(widget.friction, _angle, velocity));
      fling.then((_) => _maybeSettled());
      fling.whenCompleteOrCancel(_scheduleResume);
      return;
    }

    final projected = velocity.abs() < 0.05
        ? _angle
        : FrictionSimulation(widget.friction, _angle, velocity).finalX;
    final target = _snapped(projected);
    final spring = widget.snapSpring;
    if (spring != null && !_reduceMotion) {
      _settleWithSpring(spring, target, velocity);
      return;
    }
    final distance = (target - _angle).abs();
    final millis = velocity.abs() > 0.1
        ? (2 * distance / velocity.abs() * 1000).clamp(150.0, 1400.0)
        : 300.0;
    _animateTo(
        target, Duration(milliseconds: millis.round()), Curves.decelerate);
  }

  /// Settles on [target] with [spring], starting at [velocity] (radians per
  /// second).
  void _settleWithSpring(
      SpringDescription spring, double target, double velocity) {
    _stopMotion();
    _pauseForInteraction();
    _pendingTarget = target;
    final settle = _anim.animateWith(SpringSimulation(
      spring,
      _angle,
      target,
      velocity,
      tolerance: const Tolerance(distance: 1e-4, velocity: 1e-3),
    ));
    settle.then((_) {
      // Land exactly on the item.
      if (mounted) _anim.value = target;
      _maybeSettled();
    });
    settle.whenCompleteOrCancel(() {
      if (_pendingTarget == target) _pendingTarget = null;
      _scheduleResume();
    });
  }

  void _onDragCancel() {
    _setDragging(false);
    widget.onDragEnd?.call();
    if (widget.snapToItem) {
      _animateTo(
          _snapped(_angle), const Duration(milliseconds: 300), Curves.easeOut);
    } else {
      _maybeSettled();
      _scheduleResume();
    }
  }

  /// How far [event] should turn the wheel, in scroll pixels, or 0 if the
  /// current [MerryGoRoundCarousel.scrollBehavior] leaves it to the page.
  double _scrollDistance(PointerScrollEvent event) {
    var delta = event.scrollDelta;
    // Desktop embedders other than macOS report Shift + wheel as a vertical
    // scroll; treat it as horizontal, like Flutter's own scroll views do.
    if (event.kind == PointerDeviceKind.mouse &&
        delta.dx == 0 &&
        HardwareKeyboard.instance.isShiftPressed) {
      delta = Offset(delta.dy, 0);
    }
    final horizontal = delta.dx.abs() > delta.dy.abs();
    switch (widget.scrollBehavior) {
      case MerryGoRoundScrollBehavior.always:
        break;
      case MerryGoRoundScrollBehavior.horizontalOnly:
        if (!horizontal) return 0;
      case MerryGoRoundScrollBehavior.whenFocused:
        if (!_focusNode.hasFocus) return 0;
      case MerryGoRoundScrollBehavior.never:
        return 0;
    }
    return horizontal ? delta.dx : delta.dy;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (widget.itemCount == 0 || event is! PointerScrollEvent) return;
    final d = _scrollDistance(event);
    // Only claim scrolls we handle; the rest reach an enclosing scroll view.
    if (d == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (!mounted) return;
      _stopMotion();
      _pauseForInteraction();
      _anim.value -= d /
          _effectiveRadius *
          (widget.scrollWheelSensitivity ?? widget.dragSensitivity);
      _scrollEndTimer?.cancel();
      _scrollEndTimer = Timer(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        if (widget.snapToItem) {
          _animateTo(_snapped(_angle), const Duration(milliseconds: 250),
              Curves.easeOut);
        } else {
          _maybeSettled();
          _scheduleResume();
        }
      });
    });
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    // Any key press means the user is on the keyboard now: show the outline.
    if (event is KeyDownEvent) _setFocusFromPointer(false);
    if (!widget.enableKeyboard || widget.itemCount == 0) {
      return KeyEventResult.ignored;
    }
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    const duration = Duration(milliseconds: 400);
    final horizontal = widget.axis == Axis.horizontal;
    final nextKey = horizontal
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowDown;
    final previousKey =
        horizontal ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowUp;
    if (event.logicalKey == nextKey) {
      _stepBy(1, duration, Curves.easeOutCubic);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == previousKey) {
      _stepBy(-1, duration, Curves.easeOutCubic);
      return KeyEventResult.handled;
    }
    final isActivate = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter ||
        event.logicalKey == LogicalKeyboardKey.space;
    if (isActivate && widget.onItemTap != null) {
      if (event is KeyDownEvent) widget.onItemTap!(_frontIndex);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onItemTap(int index) {
    widget.onItemTap?.call(index);
    if (widget.rotateOnTap && index != _frontIndex) {
      _animateTo(_targetForIndex(index), widget.tapAnimationDuration,
          Curves.easeOutCubic);
    }
  }
}

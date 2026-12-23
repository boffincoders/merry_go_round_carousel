part of 'merry_go_round_carousel.dart';

/// Where one item is drawn.
class _Placement {
  const _Placement({
    required this.offset,
    required this.forward,
    required this.turn,
    required this.scale,
    required this.opacity,
  });

  /// The item's centre, from the centre of the ring.
  final Offset offset;

  /// How far forward it sits, from -1 (back) to 1 (front). Items are painted
  /// in this order.
  final double forward;

  /// How far it turns in 3D to follow the ring, in radians.
  final double turn;
  final double scale;
  final double opacity;

  /// [forward] from 0 (back) to 1 (front), as passed to item builders.
  double get depth => (forward + 1) / 2;
}

/// Places an item at angle [theta] on the ring (0 is the front).
///
/// All the position maths is here; the widget code only applies it.
_Placement _placeOnRing(
  double theta, {
  required double radius,
  required MerryGoRoundCarousel widget,
}) {
  final s = math.sin(theta);
  final c = math.cos(theta);
  final depth = (c + 1) / 2;
  final along = s * radius;
  final across = c * radius * widget.tilt;
  return _Placement(
    offset: widget.axis == Axis.horizontal
        ? Offset(along, across)
        : Offset(across, along),
    forward: c,
    // Follow the ring, but keep facing the viewer (no mirrored back faces).
    turn: math.atan2(s, c.abs()),
    scale: widget.backScale + (1 - widget.backScale) * depth,
    opacity: widget.backOpacity + (1 - widget.backOpacity) * depth,
  );
}

/// [value] moved by whole [period]s into `-period / 2 .. period / 2`.
double _wrap(double value, double period) {
  final r = value % period;
  return r >= period / 2 ? r - period : r;
}

/// How many places the ring has: every item, or `visibleItemCount` of them.
int _slotsOf(MerryGoRoundCarousel widget) {
  final visible = widget.visibleItemCount;
  return visible == null || visible >= widget.itemCount
      ? widget.itemCount
      : visible;
}

double _stepOf(MerryGoRoundCarousel widget) {
  final slots = _slotsOf(widget);
  return slots == 0 ? _twoPi : _twoPi / slots;
}

List<Object>? _keysOf(MerryGoRoundCarousel widget) {
  final itemKey = widget.itemKey;
  if (itemKey == null) return null;
  final keys = [for (var i = 0; i < widget.itemCount; i++) itemKey(i)];
  assert(
    keys.toSet().length == keys.length,
    'itemKey must return a different key for each item, got $keys.',
  );
  return keys;
}

/// An item on its way out: no longer in the list, still fading.
class _LeavingItem {
  const _LeavingItem(this.key, this.base, this.presence, this.child);
  final Object key;

  /// Its angle on the ring when the ring's own angle is 0.
  final double base;

  /// How visible it was when it was removed.
  final double presence;

  /// The widget it showed last; its data may be gone, so it isn't rebuilt.
  final Widget child;
}

/// A running animation between two versions of the item list.
class _ItemChange {
  const _ItemChange({
    required this.offsets,
    required this.presence,
    required this.leaving,
    required this.fromSlots,
  });

  /// How far each item that stayed starts from its new place, in radians.
  final Map<Object, double> offsets;

  /// How visible each item starts; items not listed are fully visible.
  final Map<Object, double> presence;
  final List<_LeavingItem> leaving;

  /// The number of places before the change, to resize the ring smoothly.
  final double fromSlots;
}

/// Keeps the wheel on the same item when the list of items changes.
extension _ItemChanges on _MerryGoRoundCarouselState {
  /// Progress of the running change, eased.
  double get _changeT => Curves.easeInOutCubic.transform(_change.value);

  double get _slotsNow {
    final to = _slotsOf(widget).toDouble();
    final change = _itemChange;
    return change == null
        ? to
        : change.fromSlots + (to - change.fromSlots) * _changeT;
  }

  double _offsetOf(Object? key) =>
      (_itemChange?.offsets[key] ?? 0) * (1 - _changeT);

  double _presenceOf(Object? key) {
    final from = _itemChange?.presence[key];
    return from == null ? 1 : from + (1 - from) * _changeT;
  }

  /// The items on the ring now, with their angles. With `visibleItemCount`
  /// these are the ones around the front; the rest are not built.
  List<({int index, double theta, double fade})> _itemsInView(
      MerryGoRoundCarousel of) {
    final n = of.itemCount;
    final slots = _slotsOf(of);
    final step = _stepOf(of);
    if (slots == n) {
      return [
        for (var i = 0; i < n; i++)
          (index: i, theta: _angle + i * step, fade: 1.0),
      ];
    }
    final first = (-_angle / step - slots / 2).floor();
    final result = <({int index, double theta, double fade})>[];
    for (var j = first; j <= first + slots + 1; j++) {
      final theta = _angle + j * step;
      // Items swap at the very back, fading over the last half place.
      final fade = (math.pi - theta.abs()) / (step / 2);
      if (fade > 1e-6) {
        result.add((index: j % n, theta: theta, fade: math.min(fade, 1.0)));
      }
    }
    return result;
  }

  void _handleItemsChanged(MerryGoRoundCarousel old) {
    final oldKeys = _keys;
    final keys = _keys = _keysOf(widget);
    final resized =
        old.itemCount != widget.itemCount || _stepOf(old) != _stepOf(widget);
    if (oldKeys == null || keys == null) {
      _endItemChange();
      if (resized) _keepFrontIndex(old);
    } else if (resized || !listEquals(oldKeys, keys)) {
      _keepFrontItem(old, oldKeys, keys);
    }
  }

  /// Without keys there is no way to tell items apart, so the wheel stays on
  /// the same position in the list.
  void _keepFrontIndex(MerryGoRoundCarousel old) {
    final n = widget.itemCount;
    final previous = _lastIndex;
    final keep = n == 0 ? 0 : previous.clamp(0, n - 1);
    final wasScrolling = _scrollEndTimer?.isActive ?? false;
    _stopMotion();
    _setAngleSilently(-keep * _step);
    _lastIndex = keep;
    if (keep == previous && !wasScrolling) return;
    // Report it after this frame, because the callbacks may call setState on
    // an ancestor that is still building.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (keep != previous && _lastIndex == keep) {
        widget.onIndexChanged?.call(keep);
        widget.controller?._notify();
      }
      _maybeSettled();
      // The cancelled end-of-scroll timer would have done this.
      if (wasScrolling) _scheduleResume();
    });
  }

  void _keepFrontItem(
      MerryGoRoundCarousel old, List<Object> oldKeys, List<Object> keys) {
    final n = keys.length;
    final oldN = oldKeys.length;
    final step = _step;
    final oldStep = _stepOf(old);
    final previous = _lastIndex;
    final indexOf = {for (var i = 0; i < n; i++) keys[i]: i};

    // The front item or, if it is gone, the nearest one that is still there.
    int? found;
    for (var d = 0; d <= oldN ~/ 2 && found == null && oldN > 0; d++) {
      found = indexOf[oldKeys[(previous + d) % oldN]] ??
          indexOf[oldKeys[(previous - d) % oldN]];
    }
    final keep = found ?? (n == 0 ? 0 : previous.clamp(0, n - 1));
    final sameItem = n > 0 && oldN > 0 && keys[keep] == oldKeys[previous];

    // Where everything is drawn right now.
    final before = <Object, ({double theta, double presence})>{
      for (final item in _itemsInView(old))
        oldKeys[item.index]: (
          theta: item.theta + _offsetOf(oldKeys[item.index]),
          presence: item.fade * _presenceOf(oldKeys[item.index]),
        ),
    };
    for (final item in _itemChange?.leaving ?? const <_LeavingItem>[]) {
      before.putIfAbsent(
          item.key,
          () => (
                theta: _angle + item.base,
                presence: item.presence * (1 - _changeT),
              ));
    }
    final slotsBefore = _itemChange == null
        ? _slotsOf(old).toDouble()
        : _itemChange!.fromSlots +
            (_slotsOf(old) - _itemChange!.fromSlots) * _changeT;

    // Where the wheel was heading, and how far it was from its front item.
    final pending = _pendingTarget;
    final targetKey = pending == null || oldN == 0
        ? null
        : oldKeys[(-pending / oldStep).round() % oldN];
    final fraction = sameItem
        ? (_wrap(_angle + previous * oldStep, oldStep * oldN) / oldStep)
            .clamp(-0.499, 0.499)
        : 0.0;

    _stopMotion();
    _setAngleSilently((fraction - keep) * step);
    _lastIndex = keep;
    if (oldN == 0 || n == 0) {
      _settledIndex = keep;
    } else {
      _settledIndex = _settledIndex < 0 || _settledIndex >= oldN
          ? -1
          : indexOf[oldKeys[_settledIndex]] ?? -1;
    }
    _startItemChange(keys, before, slotsBefore, animate: oldN > 0 && n > 0);

    final notify = n > 0 && oldN > 0 && (keep != previous || !sameItem);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.itemCount == 0) return;
      if (notify && _lastIndex == keep) {
        widget.onIndexChanged?.call(keep);
        widget.controller?._notify();
      }
      if (mounted) _continueMotion(targetKey);
    });
  }

  void _startItemChange(
    List<Object> keys,
    Map<Object, ({double theta, double presence})> before,
    double slotsBefore, {
    required bool animate,
  }) {
    if (!animate ||
        _reduceMotion ||
        widget.itemChangeDuration <= Duration.zero) {
      _endItemChange();
      return;
    }
    final offsets = <Object, double>{};
    final presence = <Object, double>{};
    final inView = <Object>{};
    for (final item in _itemsInView(widget)) {
      final key = keys[item.index];
      final was = before[key];
      inView.add(key);
      if (was == null) {
        presence[key] = 0;
      } else {
        offsets[key] = _wrap(was.theta - item.theta, _twoPi);
        if (was.presence < 1) presence[key] = was.presence;
      }
    }
    final leaving = <_LeavingItem>[];
    before.forEach((key, was) {
      final child = _shown[key];
      if (inView.contains(key) || child == null) return;
      leaving.add(_LeavingItem(key, was.theta - _angle, was.presence, child));
    });
    _itemChange = _ItemChange(
      offsets: offsets,
      presence: presence,
      leaving: leaving,
      fromSlots: slotsBefore,
    );
    _change
      ..duration = widget.itemChangeDuration
      ..forward(from: 0);
  }

  void _endItemChange() {
    _change.stop();
    _itemChange = null;
  }

  /// Picks up a turn that the change interrupted.
  void _continueMotion(Object? targetKey) {
    if (_dragging || _anim.isAnimating) return;
    final target = targetKey == null ? -1 : (_keys?.indexOf(targetKey) ?? -1);
    const duration = Duration(milliseconds: 300);
    if (target >= 0 && target != _frontIndex) {
      _animateTo(_targetForIndex(target), duration, Curves.easeOut);
    } else if (widget.snapToItem &&
        !_isAutoRotating &&
        (_snapped(_angle) - _angle).abs() > 1e-6) {
      _animateTo(_snapped(_angle), duration, Curves.easeOut);
    } else {
      _maybeSettled();
      if (_interactionPause) _scheduleResume();
    }
  }
}

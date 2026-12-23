part of 'merry_go_round_carousel.dart';

/// Positions the items on the ring and wraps them in the gesture, focus and
/// semantics widgets.
extension _CarouselLayout on _MerryGoRoundCarouselState {
  /// Radius used when `radius` is null: big enough to space the items
  /// `itemSpacing` item-widths (item-heights for a vertical ring) apart, but
  /// no bigger than the available space.
  double _autoRadius(BoxConstraints constraints, Size itemSize) {
    final n = math.max(_slotsNow, 3.0);
    final horizontal = widget.axis == Axis.horizontal;
    final along = horizontal ? itemSize.width : itemSize.height;
    final natural = along * widget.itemSpacing * n / _twoPi;
    final bounded =
        horizontal ? constraints.hasBoundedWidth : constraints.hasBoundedHeight;
    if (!bounded) return natural;
    final space = horizontal ? constraints.maxWidth : constraints.maxHeight;
    final fit = math.max(0.0, (space - along) / 2);
    return math.min(natural, fit);
  }

  /// Builds one item: [child] at [place], turned, scaled and faded.
  ///
  /// [index] is null for an item that has been removed from the list and is
  /// fading out; it can't be tapped and screen readers don't see it.
  _DepthEntry _buildItem(
    BuildContext context, {
    required Widget child,
    required _Placement place,
    required Offset center,
    required double presence,
    required int? index,
    required Object? itemKey,
    required bool focused,
    required bool front,
  }) {
    final itemSize = widget.itemSize;
    if (widget.addRepaintBoundaries) {
      child = RepaintBoundary(child: child);
    }
    // The wrappers below are always present, whatever the item's depth or
    // focus, so the item keeps the same widget tree as it moves round the
    // ring and stateful items (and an open expansion) keep their state.
    //
    // The focus outline sits inside the 3D turn and depth scale, so it
    // moves with the item.
    child = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: focused
          ? widget.focusDecoration ?? _defaultFocusDecoration(context)
          : const BoxDecoration(),
      child: child,
    );
    if (widget.faceOutward) {
      final transform = Matrix4.identity()..setEntry(3, 2, widget.perspective);
      if (widget.axis == Axis.horizontal) {
        transform.rotateY(-place.turn);
      } else {
        transform.rotateX(place.turn);
      }
      child = Transform(
        alignment: Alignment.center,
        transform: transform,
        child: child,
      );
    }
    // Opacity 1 paints the child directly, without an extra layer.
    child = Opacity(opacity: place.opacity * presence, child: child);

    child = Transform.scale(
      scale: place.scale * (0.6 + 0.4 * presence),
      // Screen readers go through the items in list order, not in
      // the order they happen to be painted.
      child: Semantics(
        container: true,
        sortKey: OrdinalSortKey((index ?? 0).toDouble()),
        selected: front,
        child: MouseRegion(
          cursor: widget.rotateOnTap || widget.onItemTap != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (index != null) _onItemTap(index);
            },
            child: child,
          ),
        ),
      ),
    );
    if (itemKey != null) {
      child = IgnorePointer(
        ignoring: index == null,
        child: ExcludeSemantics(excluding: index == null, child: child),
      );
    }
    return _DepthEntry(
      place.forward,
      Positioned(
        key:
            itemKey == null ? ValueKey<int>(index!) : ValueKey<Object>(itemKey),
        left: center.dx + place.offset.dx - itemSize.width / 2,
        top: center.dy + place.offset.dy - itemSize.height / 2,
        width: itemSize.width,
        height: itemSize.height,
        child: child,
      ),
    );
  }

  /// Builds the ring for the space the parent allows.
  Widget _buildRing(BuildContext context, BoxConstraints constraints) {
    final itemSize = widget.itemSize;
    assert(
      itemSize.width > 0 &&
          itemSize.height > 0 &&
          itemSize.width.isFinite &&
          itemSize.height.isFinite,
      'itemSize must be positive and finite, got $itemSize',
    );
    final front = _frontIndex;
    final showFocus = _showFocus;
    final radius = widget.radius ?? _autoRadius(constraints, itemSize);
    _effectiveRadius = math.max(radius, 1.0);

    final horizontal = widget.axis == Axis.horizontal;
    final size = constraints.constrain(horizontal
        ? Size(
            radius * 2 + itemSize.width,
            itemSize.height + radius * 2 * widget.tilt,
          )
        : Size(
            itemSize.width + radius * 2 * widget.tilt,
            radius * 2 + itemSize.height,
          ));
    final cx = size.width / 2;
    final cy = size.height / 2;

    final keys = _keys;
    final entries = <_DepthEntry>[];
    final shown = <Object>{};
    for (final item in _itemsInView(widget)) {
      final i = item.index;
      final key = keys?[i];
      final place = _placeOnRing(item.theta + _offsetOf(key),
          radius: radius, widget: widget);
      Widget child = widget.itemDependsOnDepth
          ? widget.itemBuilder(context, i, place.depth)
          // Built with the state's context, so a change in an inherited
          // widget the item uses clears the cache (didChangeDependencies).
          : _itemCache[i] ??= widget.itemBuilder(this.context, i, place.depth);
      if (key != null) {
        shown.add(key);
        _shown[key] = child;
      }
      entries.add(_buildItem(
        context,
        child: child,
        place: place,
        center: Offset(cx, cy),
        presence: item.fade * _presenceOf(key),
        index: i,
        itemKey: key,
        focused: showFocus && i == front,
        front: i == front,
      ));
    }
    if (keys != null) {
      for (final item in _itemChange?.leaving ?? const <_LeavingItem>[]) {
        // Turned back into view, or added again, while it was leaving.
        if (!shown.add(item.key)) continue;
        entries.add(_buildItem(
          context,
          child: item.child,
          place:
              _placeOnRing(_angle + item.base, radius: radius, widget: widget),
          center: Offset(cx, cy),
          presence: item.presence * (1 - _changeT),
          index: null,
          itemKey: item.key,
          focused: false,
          front: false,
        ));
      }
      _shown.removeWhere((key, _) => !shown.contains(key));
    }

    if (widget.center != null) {
      entries.add(_DepthEntry(
        0,
        Positioned.fill(
          key: const ValueKey<String>('merry_go_round_center'),
          child: Center(child: widget.center),
        ),
      ));
    }

    entries.sort((a, b) => a.depth.compareTo(b.depth));

    Widget wheel = SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [for (final e in entries) e.child],
      ),
    );

    if (widget.enableDrag) {
      wheel = MouseRegion(
        cursor:
            _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        child: horizontal
            ? GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: _onDragStart,
                onHorizontalDragUpdate: _onDragUpdate,
                onHorizontalDragEnd: _onDragEnd,
                onHorizontalDragCancel: _onDragCancel,
                child: wheel,
              )
            : GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: _onDragStart,
                onVerticalDragUpdate: _onDragUpdate,
                onVerticalDragEnd: _onDragEnd,
                onVerticalDragCancel: _onDragCancel,
                child: wheel,
              ),
      );
    }

    wheel = Focus(
      focusNode: _focusNode,
      canRequestFocus: widget.enableKeyboard,
      skipTraversal: !widget.enableKeyboard,
      onFocusChange: _setHasFocus,
      onKeyEvent: _onKeyEvent,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) {
          if (!widget.enableKeyboard) return;
          _setFocusFromPointer(true);
          _focusNode.requestFocus();
        },
        onPointerSignal: _onPointerSignal,
        child: wheel,
      ),
    );

    // Screen readers see the carousel as one adjustable control
    // ("3 of 8"; swipe up/down to rotate) containing the items.
    final n = widget.itemCount;
    const duration = Duration(milliseconds: 400);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      value: n == 0 ? null : widget.semanticValueBuilder(front, n),
      increasedValue:
          n < 2 ? null : widget.semanticValueBuilder((front + 1) % n, n),
      decreasedValue:
          n < 2 ? null : widget.semanticValueBuilder((front + n - 1) % n, n),
      onIncrease:
          n < 2 ? null : () => _stepBy(1, duration, Curves.easeOutCubic),
      onDecrease:
          n < 2 ? null : () => _stepBy(-1, duration, Curves.easeOutCubic),
      child: wheel,
    );
  }
}

/// Focus outline used when `focusDecoration` is null.
Decoration _defaultFocusDecoration(BuildContext context) {
  final color =
      DefaultSelectionStyle.of(context).cursorColor ?? const Color(0xFF1E88E5);
  return BoxDecoration(
    border: Border.all(color: color, width: 3),
    borderRadius: const BorderRadius.all(Radius.circular(8)),
  );
}

/// An item (or the center widget) with how far forward it sits, used to paint
/// back items first.
class _DepthEntry {
  const _DepthEntry(this.depth, this.child);
  final double depth;
  final Widget child;
}

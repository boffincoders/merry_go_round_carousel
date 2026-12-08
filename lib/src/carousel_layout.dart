part of 'merry_go_round_carousel.dart';

/// Positions the items on the ring and wraps them in the gesture, focus and
/// semantics widgets.
extension _CarouselLayout on _MerryGoRoundCarouselState {
  /// Radius used when `radius` is null: big enough to space the items
  /// `itemSpacing` item-widths (item-heights for a vertical ring) apart, but
  /// no bigger than the available space.
  double _autoRadius(BoxConstraints constraints, Size itemSize) {
    final n = math.max(widget.itemCount, 3);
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

    final entries = <_DepthEntry>[];
    for (var i = 0; i < widget.itemCount; i++) {
      final theta = _angle + i * _step;
      final s = math.sin(theta);
      final c = math.cos(theta);
      final depth = (c + 1) / 2; // 0 = back, 1 = front
      final scale = widget.backScale + (1 - widget.backScale) * depth;
      final opacity = widget.backOpacity + (1 - widget.backOpacity) * depth;

      Widget child = widget.itemDependsOnDepth
          ? widget.itemBuilder(context, i, depth)
          // Built with the state's context, so a change in an inherited
          // widget the item uses clears the cache (didChangeDependencies).
          : _itemCache[i] ??= widget.itemBuilder(this.context, i, depth);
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
        decoration: showFocus && i == front
            ? widget.focusDecoration ?? _defaultFocusDecoration(context)
            : const BoxDecoration(),
        child: child,
      );
      if (widget.faceOutward) {
        // Turn the item to follow the ring, but keep it facing the viewer
        // (no mirrored back faces).
        final faceAngle = math.atan2(s, c.abs());
        final transform = Matrix4.identity()
          ..setEntry(3, 2, widget.perspective);
        if (horizontal) {
          transform.rotateY(-faceAngle);
        } else {
          transform.rotateX(faceAngle);
        }
        child = Transform(
          alignment: Alignment.center,
          transform: transform,
          child: child,
        );
      }
      // Opacity 1 paints the child directly, without an extra layer.
      child = Opacity(opacity: opacity, child: child);

      entries.add(_DepthEntry(
        c,
        Positioned(
          key: ValueKey<int>(i),
          left: (horizontal ? cx + s * radius : cx + c * radius * widget.tilt) -
              itemSize.width / 2,
          top: (horizontal ? cy + c * radius * widget.tilt : cy + s * radius) -
              itemSize.height / 2,
          width: itemSize.width,
          height: itemSize.height,
          child: Transform.scale(
            scale: scale,
            // Screen readers go through the items in list order, not in
            // the order they happen to be painted.
            child: Semantics(
              container: true,
              sortKey: OrdinalSortKey(i.toDouble()),
              selected: i == front,
              child: MouseRegion(
                cursor: widget.rotateOnTap || widget.onItemTap != null
                    ? SystemMouseCursors.click
                    : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onItemTap(i),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ));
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

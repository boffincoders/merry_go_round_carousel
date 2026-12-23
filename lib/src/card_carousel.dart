import 'package:expandable_animation/expandable_animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'card_style.dart';
import 'merry_go_round_carousel.dart';

/// Builds the content of the card for [item]. `depth` is 0 at the back of
/// the ring and 1 at the front.
typedef MerryGoRoundCardBuilder<T> = Widget Function(
  BuildContext context,
  T item,
  int index,
  double depth,
);

/// Builds the expanded view for [item].
typedef MerryGoRoundDetailBuilder<T> = Widget Function(
  BuildContext context,
  T item,
  int index,
);

/// Builds the thumbnail for [item] in the thumbnail bar. `selected` is true
/// for the item at the front of the ring.
typedef MerryGoRoundThumbnailBuilder<T> = Widget Function(
  BuildContext context,
  T item,
  int index,
  bool selected,
);

/// The upward fling speed, in logical pixels per second, that expands the
/// front card when [MerryGoRoundCardCarousel.expandOnSwipeUp] is on.
const double _kSwipeUpVelocity = 300;

/// How far forward (depth) a card must be before it starts blending from
/// [MerryGoRoundCardCarousel.style] to [MerryGoRoundCardCarousel.frontStyle].
const double _kFrontStyleStart = 0.9;

/// Space between the ring and the thumbnail bar.
const double _kThumbnailGap = 16;

/// A ready-made card carousel: your items on a 3D ring, drawn as styled
/// cards, and the front card expands into a full-screen detail view.
///
/// Tap the front card (or swipe it up, or press Enter while the carousel has
/// focus) and it lifts out of the ring and morphs into the view built by
/// [detailBuilder]. Drag the view down, press the back button or Escape, or
/// call `ExpandableAnimation.of(context).collapse()` from inside it, and it
/// shrinks back into its place on the ring. Tapping a card that isn't at the
/// front turns the ring to it first.
///
/// The transition comes from the
/// [expandable_animation](https://pub.dev/packages/expandable_animation)
/// package: shared elements (`ExpandableAnimationSlot`), springs, sheets and
/// dialogs, and drag-to-dismiss all work here too.
///
/// ```dart
/// MerryGoRoundCardCarousel<Destination>(
///   items: destinations,
///   style: const MerryGoRoundCardStyle(
///     backgroundColor: Color(0xFF263238),
///     borderColor: Color(0x33FFFFFF),
///     borderWidth: 1,
///   ),
///   frontStyle: const MerryGoRoundCardStyle(
///     backgroundColor: Color(0xFF263238),
///     borderColor: Color(0xFFFFC107),
///     borderWidth: 3,
///   ),
///   cardBuilder: (context, item, index, depth) => DestinationCard(item),
///   detailBuilder: (context, item, index) => DestinationPage(item),
///   thumbnailBuilder: (context, item, index, selected) =>
///       DestinationThumb(item, selected: selected),
/// )
/// ```
class MerryGoRoundCardCarousel<T> extends StatefulWidget {
  /// Creates a card carousel for [items].
  const MerryGoRoundCardCarousel({
    super.key,
    required this.items,
    required this.cardBuilder,
    required this.detailBuilder,
    this.itemKey,
    this.itemChangeDuration = const Duration(milliseconds: 400),
    this.visibleItemCount,
    this.cardDependsOnDepth = true,
    this.style = defaultStyle,
    this.frontStyle,
    this.expandedColor,
    this.expandedBorderRadius = BorderRadius.zero,
    this.mode,
    this.physics,
    this.duration,
    this.curve,
    this.enableDragToDismiss = true,
    this.expandOnTap = true,
    this.expandOnSwipeUp = true,
    this.snapshotTransitions = false,
    this.thumbnailBuilder,
    this.thumbnailSize = const Size(48, 48),
    this.thumbnailSpacing = 8,
    this.controller,
    this.initialIndex = 0,
    this.itemSize = const Size(140, 190),
    this.radius,
    this.itemSpacing = 1.6,
    this.tilt = 0.25,
    this.backOpacity = 0.55,
    this.axis = Axis.horizontal,
    this.snapSpring,
    this.focusDecoration,
    this.autoRotate = false,
    this.autoRotateSpeed = 0.35,
    this.center,
    this.semanticLabel,
    this.scrollBehavior = MerryGoRoundScrollBehavior.always,
    this.enableKeyboard = true,
    this.onIndexChanged,
    this.onSelectedItemChanged,
    this.onExpanded,
    this.onCollapsed,
  })  : assert(initialIndex >= 0),
        assert(thumbnailSpacing >= 0);

  /// The style used when none is given: a white card with rounded corners
  /// and a soft shadow.
  static const MerryGoRoundCardStyle defaultStyle = MerryGoRoundCardStyle(
    backgroundColor: Color(0xFFFFFFFF),
    boxShadow: [
      BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6)),
    ],
  );

  /// The items, one card each.
  final List<T> items;

  /// Identifies an item, for example by its database id:
  /// `itemKey: (product, index) => product.id`.
  ///
  /// The ring, the thumbnails and an open card then follow their item when
  /// [items] changes, and the change is animated. If the item of an open card
  /// is removed, the card closes. See [MerryGoRoundCarousel.itemKey].
  final Object Function(T item, int index)? itemKey;

  /// How long cards take to move, fade in and fade out when [items] changes.
  /// See [MerryGoRoundCarousel.itemChangeDuration].
  final Duration itemChangeDuration;

  /// The most cards on the ring at a time, for long lists. The thumbnail bar
  /// then builds only the thumbnails in view too. See
  /// [MerryGoRoundCarousel.visibleItemCount].
  final int? visibleItemCount;

  /// Builds the content of each card. The carousel draws the card itself
  /// (background, border, corners, shadow) from [style] and [frontStyle].
  final MerryGoRoundCardBuilder<T> cardBuilder;

  /// Whether [cardBuilder] uses its `depth` argument.
  ///
  /// When true (the default), [cardBuilder] is called for every card on
  /// every frame while the ring turns. Set it to false when the card content
  /// looks the same wherever the card is: each card's content is then built
  /// once and reused, which saves work on every frame. The card itself
  /// ([style] blending into [frontStyle]) still follows the depth.
  final bool cardDependsOnDepth;

  /// Builds the expanded view of an item.
  final MerryGoRoundDetailBuilder<T> detailBuilder;

  /// The look of the cards. Defaults to [defaultStyle].
  final MerryGoRoundCardStyle style;

  /// The look of the card at the front. Cards blend from [style] to this one
  /// as they come round to the front. Defaults to [style].
  final MerryGoRoundCardStyle? frontStyle;

  /// The color of the expanded view's surface. The card's color morphs into
  /// it. Defaults to the front card's background color.
  final Color? expandedColor;

  /// The corner radius of the expanded view. Defaults to square corners.
  final BorderRadius expandedBorderRadius;

  /// Where the card expands to: full screen (the default), a dialog, a
  /// sheet or custom bounds. See `ExpandableAnimationMode`.
  final ExpandableAnimationMode? mode;

  /// Spring physics for the expansion. Overrides [duration] and [curve].
  final ExpandableAnimationPhysics? physics;

  /// How long the expansion takes. Defaults to 400 milliseconds.
  final Duration? duration;

  /// The easing of the expansion. Defaults to `Curves.easeInOutCubic`.
  final Curve? curve;

  /// Whether the expanded view can be dragged down to close it. Defaults to
  /// `true`.
  final bool enableDragToDismiss;

  /// Whether tapping the front card (or pressing Enter or Space while the
  /// carousel has focus) expands it. Defaults to `true`.
  final bool expandOnTap;

  /// Whether flinging the front card upwards expands it. Defaults to `true`.
  /// Ignored for a vertical [axis], where swiping up turns the ring. Turn it
  /// off inside a vertically scrolling page, where an upward drag
  /// over the card should scroll the page.
  final bool expandOnSwipeUp;

  /// Whether the card and the expanded view are drawn from snapshots while
  /// they morph, instead of being repainted every frame. Defaults to `false`.
  ///
  /// This keeps transitions smooth when the card or the expanded view is
  /// expensive to paint (large images, blurs, long lists). The live widgets
  /// come back as soon as the transition ends. Content that changes during
  /// the transition (an image that finishes loading, an animation) appears
  /// when it ends. Snapshots are raster images, so they can look slightly
  /// soft while they are scaled up.
  final bool snapshotTransitions;

  /// Builds a thumbnail for each item in a bar under the ring. Tapping a
  /// thumbnail turns the ring to that item. No bar is shown when this is
  /// null.
  final MerryGoRoundThumbnailBuilder<T>? thumbnailBuilder;

  /// The size of each thumbnail. Defaults to 48 × 48.
  final Size thumbnailSize;

  /// The space between thumbnails. Defaults to 8.
  final double thumbnailSpacing;

  /// Controls the ring from outside: `next()`, `animateToIndex()` and so on.
  final MerryGoRoundController? controller;

  /// The item at the front when the carousel is first built, if there is no
  /// [controller].
  final int initialIndex;

  /// The size of each card at the front of the ring. Defaults to 140 × 190.
  final Size itemSize;

  /// The ring's radius. See [MerryGoRoundCarousel.radius].
  final double? radius;

  /// The space per card around the ring, in card widths. See
  /// [MerryGoRoundCarousel.itemSpacing].
  final double itemSpacing;

  /// How much the ring is seen from above. See [MerryGoRoundCarousel.tilt].
  final double tilt;

  /// Opacity of the card at the very back. With 1, cards don't fade, which is
  /// cheaper to paint. See [MerryGoRoundCarousel.backOpacity].
  final double backOpacity;

  /// Drawn over the front card while the carousel shows its keyboard focus
  /// highlight (after tabbing to it, or pressing a key while it has focus).
  ///
  /// When null, a 3 px border in the ambient
  /// [DefaultSelectionStyle.cursorColor] (the theme's primary colour in a
  /// `MaterialApp`), with the same corners as the front card.
  final Decoration? focusDecoration;

  /// The direction the ring turns in. See [MerryGoRoundCarousel.axis].
  final Axis axis;

  /// Spring used to settle on an item after a swipe. See
  /// [MerryGoRoundCarousel.snapSpring].
  final SpringDescription? snapSpring;

  /// Whether the ring turns on its own. It stops while a card is expanded.
  final bool autoRotate;

  /// The auto-rotation speed in radians per second. Positive values turn
  /// towards the next item, the same way as `next()`, so the front item and
  /// the thumbnail selection move forwards through [items]; negative values
  /// go backwards.
  final double autoRotateSpeed;

  /// A widget in the middle of the ring.
  final Widget? center;

  /// What screen readers call the carousel.
  final String? semanticLabel;

  /// Which mouse-wheel and trackpad scrolls turn the ring.
  final MerryGoRoundScrollBehavior scrollBehavior;

  /// Whether the arrow keys turn the ring and Enter expands the front card.
  final bool enableKeyboard;

  /// Called when a different card reaches the front, also during a spin.
  final ValueChanged<int>? onIndexChanged;

  /// Called when the ring comes to rest on a different card.
  final ValueChanged<int>? onSelectedItemChanged;

  /// Called when a card has finished expanding.
  final ValueChanged<int>? onExpanded;

  /// Called when an expanded card has finished collapsing back into the
  /// ring.
  final ValueChanged<int>? onCollapsed;

  @override
  State<MerryGoRoundCardCarousel<T>> createState() =>
      MerryGoRoundCardCarouselState<T>();
}

/// The state of a [MerryGoRoundCardCarousel]. Use a `GlobalKey` to expand
/// and collapse cards from code.
class MerryGoRoundCardCarouselState<T>
    extends State<MerryGoRoundCardCarousel<T>> {
  MerryGoRoundController? _ownedController;
  final Map<Object, GlobalKey> _thumbnailKeys = {};
  final ScrollController _thumbnailScroll = ScrollController();

  /// The cards on the ring, by [_idOf].
  final Map<Object, _CardHostState> _hosts = {};

  /// Card contents built once, when `cardDependsOnDepth` is false.
  final Map<int, Widget> _cardCache = {};
  int _front = 0;

  /// Items that are expanded or on their way in or out, by [_idOf].
  final Set<Object> _open = {};

  MerryGoRoundController get _controller =>
      widget.controller ?? _ownedController!;

  /// The index of the expanded card, or null when none is.
  int? get expandedIndex => _open.isEmpty ? null : _indexOf(_open.first);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController =
          MerryGoRoundController(initialIndex: widget.initialIndex);
    }
    _front = _controller.currentIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cardCache.clear();
  }

  @override
  void didUpdateWidget(MerryGoRoundCardCarousel<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _cardCache.clear();
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null) {
        _ownedController =
            MerryGoRoundController(initialIndex: _controller.currentIndex);
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
    }
    if (widget.itemKey != null && oldWidget.itemKey != null) {
      for (final id in _open) {
        final host = _hosts[id];
        if (host == null || _indexOf(id) != null) continue;
        // The open card's item is gone: close it. Its card stays on the ring
        // until it has faded out.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (host.mounted) host.expander.collapse();
        });
      }
    }
    if (widget.thumbnailBuilder != null) {
      final ids = {for (var i = 0; i < widget.items.length; i++) _idOf(i)};
      _thumbnailKeys.removeWhere((id, _) => !ids.contains(id));
    }
  }

  @override
  void dispose() {
    _thumbnailScroll.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  /// What identifies the item at [index]: its key or, without keys, its
  /// place in the list.
  Object _idOf(int index) =>
      widget.itemKey?.call(widget.items[index], index) ?? index;

  /// Where the item identified by [id] is now, or null if it is gone.
  int? _indexOf(Object id) {
    for (var i = 0; i < widget.items.length; i++) {
      if (_idOf(i) == id) return i;
    }
    return null;
  }

  /// Called when a card leaves the ring for good.
  void _onHostDisposed(Object id, _CardHostState host) {
    if (_hosts[id] == host) _hosts.remove(id);
    // It was open: let auto-rotation carry on.
    if (_open.remove(id) && widget.autoRotate) _rebuild();
  }

  /// Expands the card at [index], or the front card when [index] is null.
  ///
  /// A card that isn't at the front is turned to the front first.
  Future<void> expand([int? index]) async {
    if (widget.items.isEmpty) return;
    var target = index ?? _controller.currentIndex;
    final id = _idOf(target);
    if (target != _controller.currentIndex) {
      await _controller.animateToIndex(target);
      if (!mounted) return;
      // The list may have changed meanwhile.
      final now = _indexOf(id);
      if (now == null) return;
      target = now;
    }
    if (_hosts[id] == null) {
      // Not on the ring until this frame (see `visibleItemCount`).
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    await _hosts[id]?.expander.expand();
  }

  /// Collapses the expanded card, if any.
  Future<void> collapse() async {
    if (_open.isEmpty) return;
    await _hosts[_open.first]?.expander.collapse();
  }

  void _onPhaseChanged(Object id, ExpandableAnimationPhase phase) {
    final wasOpen = _open.isNotEmpty;
    if (phase == ExpandableAnimationPhase.collapsed) {
      _open.remove(id);
    } else {
      _open.add(id);
    }
    if (widget.snapshotTransitions) {
      _hosts[id]?.snapshotting.value = phase.isAnimating;
    }
    // Stop auto-rotation while a card is open.
    if (wasOpen != _open.isNotEmpty && widget.autoRotate) _rebuild();
  }

  /// Rebuilds now, or after the frame when called during a build.
  void _rebuild() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  void _onItemTap(int index) {
    if (widget.expandOnTap && index == _controller.currentIndex) {
      _hosts[_idOf(index)]?.expander.expand();
    }
  }

  /// The keyboard focus outline: the same corners as the front card, so it
  /// follows the card's outline instead of cutting across its corners.
  Decoration _focusDecoration(BuildContext context) {
    final color = DefaultSelectionStyle.of(context).cursorColor ??
        const Color(0xFF1E88E5);
    return BoxDecoration(
      border: Border.all(color: color, width: 3),
      borderRadius: (widget.frontStyle ?? widget.style).borderRadius,
    );
  }

  MerryGoRoundCardStyle _styleAt(double depth) {
    final front = widget.frontStyle;
    if (front == null || depth <= _kFrontStyleStart) return widget.style;
    final t = (depth - _kFrontStyleStart) / (1 - _kFrontStyleStart);
    if (t >= 1) return front;
    return MerryGoRoundCardStyle.lerp(widget.style, front, t);
  }

  Widget _snapshot(_CardHostState host, Widget child) {
    if (!widget.snapshotTransitions) return child;
    return _SnapshotWhile(active: host.snapshotting, child: child);
  }

  Widget _buildCard(BuildContext context, int index, double depth) {
    final item = widget.items[index];
    final id = _idOf(index);
    final style = _styleAt(depth);
    final frontStyle = widget.frontStyle ?? widget.style;
    Widget card = MerryGoRoundCard(
      style: style,
      child: widget.cardDependsOnDepth
          ? widget.cardBuilder(context, item, index, depth)
          // Built with this state's context, so a change in an inherited
          // widget the card uses clears the cache.
          : _cardCache[index] ??=
              widget.cardBuilder(this.context, item, index, depth),
    );
    // On a vertical ring an upward swipe turns the ring instead.
    if (widget.expandOnSwipeUp && widget.axis == Axis.horizontal) {
      card = GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.velocity.pixelsPerSecond.dy < -_kSwipeUpVelocity &&
              index == _controller.currentIndex) {
            _hosts[id]?.expander.expand();
          }
        },
        child: card,
      );
    }
    return _CardHost(
      onCreated: (host) => _hosts[id] = host,
      onDisposed: (host) => _onHostDisposed(id, host),
      builder: (context, host) => ExpandableAnimation(
        controller: host.expander,
        expandOnTap: false,
        mode: widget.mode,
        physics: widget.physics,
        duration: widget.duration,
        curve: widget.curve,
        borderRadius: frontStyle.borderRadius,
        expandedBorderRadius: widget.expandedBorderRadius,
        collapsedColor: frontStyle.backgroundColor,
        expandedColor: widget.expandedColor ?? frontStyle.backgroundColor,
        enableDragToDismiss: widget.enableDragToDismiss,
        onPhaseChanged: (phase) => _onPhaseChanged(id, phase),
        onExpanded: () => widget.onExpanded?.call(index),
        onCollapsed: () => widget.onCollapsed?.call(index),
        expandedBuilder: (context) => _snapshot(
          host,
          widget.detailBuilder(context, item, index),
        ),
        child: _SemanticsFollowVisibility(child: _snapshot(host, card)),
      ),
    );
  }

  /// Scrolls the thumbnail bar so the thumbnail of [index] is visible.
  void _revealThumbnail(int index) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= widget.items.length) return;
      if (widget.visibleItemCount != null) {
        // The bar is lazy: this thumbnail may not be built, so work out
        // where it is.
        if (!_thumbnailScroll.hasClients || index != _front) return;
        final position = _thumbnailScroll.position;
        final extent = widget.thumbnailSize.width + widget.thumbnailSpacing;
        final offset = index * extent +
            widget.thumbnailSize.width / 2 -
            position.viewportDimension / 2;
        _thumbnailScroll.animateTo(
          offset.clamp(position.minScrollExtent, position.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        return;
      }
      final context = _thumbnailKeys[_idOf(index)]?.currentContext;
      if (context == null || index != _front) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildThumbnail(BuildContext context, int i, {required Key key}) {
    final n = widget.items.length;
    return Semantics(
      key: key,
      button: true,
      selected: i == _front,
      label: 'Item ${i + 1} of $n',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _controller.animateToIndex(i),
        child: SizedBox.fromSize(
          size: widget.thumbnailSize,
          child: widget.thumbnailBuilder!(
              context, widget.items[i], i, i == _front),
        ),
      ),
    );
  }

  Widget _buildThumbnails(BuildContext context) {
    final n = widget.items.length;
    if (widget.visibleItemCount != null) {
      return SizedBox(
        height: widget.thumbnailSize.height,
        child: ListView.separated(
          controller: _thumbnailScroll,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: n,
          separatorBuilder: (_, __) => SizedBox(width: widget.thumbnailSpacing),
          itemBuilder: (context, i) =>
              _buildThumbnail(context, i, key: ValueKey<Object>(_idOf(i))),
        ),
      );
    }
    return SizedBox(
      height: widget.thumbnailSize.height,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) SizedBox(width: widget.thumbnailSpacing),
              _buildThumbnail(context, i,
                  key: _thumbnailKeys.putIfAbsent(_idOf(i), GlobalKey.new)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ring = MerryGoRoundCarousel.builder(
      controller: _controller,
      itemCount: widget.items.length,
      itemKey: widget.itemKey == null
          ? null
          : (i) => widget.itemKey!(widget.items[i], i),
      itemChangeDuration: widget.itemChangeDuration,
      visibleItemCount: widget.visibleItemCount,
      itemSize: widget.itemSize,
      radius: widget.radius,
      itemSpacing: widget.itemSpacing,
      tilt: widget.tilt,
      backOpacity: widget.backOpacity,
      axis: widget.axis,
      snapSpring: widget.snapSpring,
      focusDecoration: widget.focusDecoration ?? _focusDecoration(context),
      autoRotate: widget.autoRotate && _open.isEmpty,
      // Positive speeds turn towards the next item (like `next()`), so the
      // front index and the thumbnail selection move forwards through the
      // list. The plain carousel counts the other way.
      autoRotateSpeed: -widget.autoRotateSpeed,
      center: widget.center,
      semanticLabel: widget.semanticLabel,
      scrollBehavior: widget.scrollBehavior,
      enableKeyboard: widget.enableKeyboard,
      onItemTap: _onItemTap,
      onIndexChanged: (i) {
        if (widget.thumbnailBuilder != null) {
          setState(() => _front = i);
          _revealThumbnail(i);
        } else {
          _front = i;
        }
        widget.onIndexChanged?.call(i);
      },
      onSelectedItemChanged: widget.onSelectedItemChanged,
      itemBuilder: _buildCard,
    );
    if (widget.thumbnailBuilder == null || widget.items.isEmpty) return ring;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ring,
        const SizedBox(height: _kThumbnailGap),
        _buildThumbnails(context),
      ],
    );
  }
}

/// Owns what one card needs for as long as it is on the ring: the
/// controller that opens it and its snapshot switch.
class _CardHost extends StatefulWidget {
  const _CardHost({
    required this.onCreated,
    required this.onDisposed,
    required this.builder,
  });

  final ValueChanged<_CardHostState> onCreated;
  final ValueChanged<_CardHostState> onDisposed;
  final Widget Function(BuildContext context, _CardHostState host) builder;

  @override
  State<_CardHost> createState() => _CardHostState();
}

class _CardHostState extends State<_CardHost> {
  final ExpandableAnimationController expander =
      ExpandableAnimationController();
  final ValueNotifier<bool> snapshotting = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    widget.onCreated(this);
  }

  @override
  void dispose() {
    widget.onDisposed(this);
    expander.dispose();
    snapshotting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}

/// Draws [child] from a snapshot while [active] is true.
class _SnapshotWhile extends StatefulWidget {
  const _SnapshotWhile({required this.active, required this.child});

  final ValueListenable<bool> active;
  final Widget child;

  @override
  State<_SnapshotWhile> createState() => _SnapshotWhileState();
}

class _SnapshotWhileState extends State<_SnapshotWhile> {
  late final SnapshotController _snapshot =
      SnapshotController(allowSnapshotting: widget.active.value);

  @override
  void initState() {
    super.initState();
    widget.active.addListener(_sync);
  }

  @override
  void didUpdateWidget(_SnapshotWhile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      oldWidget.active.removeListener(_sync);
      widget.active.addListener(_sync);
      _sync();
    }
  }

  void _sync() => _snapshot.allowSnapshotting = widget.active.value;

  @override
  void dispose() {
    widget.active.removeListener(_sync);
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SnapshotWidget(
      controller: _snapshot,
      // Falls back to painting normally where a snapshot can't be taken
      // (platform views), instead of throwing.
      mode: SnapshotMode.permissive,
      child: widget.child,
    );
  }
}

/// Refreshes the semantics of [child] when the nearest [Visibility] shows or
/// hides it.
///
/// [ExpandableAnimation] hides its source with a [Visibility] while the
/// detail view is open. Showing it again only repaints, so the returning
/// subtree's semantics stay stale; when the ring is turning at the same time
/// (auto-rotation), the next semantics update reaches that stale subtree and
/// trips a debug assertion. Marking the child and its closest ancestors
/// here, in the same frame, brings them back into the semantics tree.
class _SemanticsFollowVisibility extends StatelessWidget {
  const _SemanticsFollowVisibility({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _SemanticsRefresh(token: Visibility.of(context), child: child);
}

class _SemanticsRefresh extends SingleChildRenderObjectWidget {
  const _SemanticsRefresh({required this.token, super.child});

  final Object token;

  @override
  _RenderSemanticsRefresh createRenderObject(BuildContext context) =>
      _RenderSemanticsRefresh(token);

  @override
  void updateRenderObject(
          BuildContext context, _RenderSemanticsRefresh renderObject) =>
      renderObject.token = token;
}

class _RenderSemanticsRefresh extends RenderProxyBox {
  _RenderSemanticsRefresh(this._token);

  Object _token;
  set token(Object value) {
    if (value == _token) return;
    _token = value;
    // Mark the render objects between here and the Visibility too: the
    // update below stops climbing at the first one that is already stale,
    // which would leave the stale ones out of the next semantics update.
    RenderObject? node = this;
    for (var i = 0; i < 6 && node != null; i++) {
      node.markNeedsSemanticsUpdate();
      node = node.parent;
    }
  }
}

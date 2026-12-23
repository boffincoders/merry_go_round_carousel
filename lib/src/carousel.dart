part of 'merry_go_round_carousel.dart';

/// A rotating "merry-go-round" carousel: items sit on a 3D ring that the user
/// can spin with a swipe, and that can also turn by itself.
class MerryGoRoundCarousel extends StatefulWidget {
  /// Creates a wheel from a fixed list of [children].
  MerryGoRoundCarousel({
    super.key,
    required List<Widget> children,
    this.controller,
    this.initialIndex = 0,
    this.radius,
    this.itemKey,
    this.itemChangeDuration = const Duration(milliseconds: 400),
    this.visibleItemCount,
    this.itemSpacing = 1.6,
    this.itemSize = const Size(110, 150),
    this.tilt = 0.25,
    this.backScale = 0.55,
    this.backOpacity = 0.55,
    this.faceOutward = true,
    this.perspective = 0.0015,
    this.autoRotate = false,
    this.autoRotateSpeed = 0.35,
    this.autoRotateResumeDelay = const Duration(seconds: 2),
    this.enableDrag = true,
    this.dragSensitivity = 1.0,
    this.scrollBehavior = MerryGoRoundScrollBehavior.always,
    this.scrollWheelSensitivity,
    this.enableKeyboard = true,
    this.snapToItem = true,
    this.friction = 0.08,
    this.snapSpring,
    this.axis = Axis.horizontal,
    this.rotateOnTap = true,
    this.tapAnimationDuration = const Duration(milliseconds: 500),
    this.onIndexChanged,
    this.onSelectedItemChanged,
    this.onItemTap,
    this.onDragStart,
    this.onDragEnd,
    this.center,
    this.addRepaintBoundaries = true,
    this.semanticLabel,
    this.semanticValueBuilder = _defaultSemanticValue,
    this.showFocusHighlight = true,
    this.focusDecoration,
  })  : itemCount = children.length,
        itemBuilder =
            ((BuildContext _, int index, double __) => children[index]),
        // The same widgets every frame: Flutter skips rebuilding them.
        itemDependsOnDepth = true,
        assert(initialIndex >= 0),
        assert(visibleItemCount == null || visibleItemCount >= 3,
            'visibleItemCount must be at least 3'),
        assert((radius ?? 1) > 0 && (radius ?? 1) < double.infinity),
        assert(itemSpacing > 0 && itemSpacing < double.infinity),
        assert(tilt >= 0 && tilt < double.infinity),
        assert(backScale > 0 && backScale <= 1),
        assert(backOpacity >= 0 && backOpacity <= 1),
        assert(perspective >= 0 && perspective < double.infinity),
        assert(autoRotateSpeed > -double.infinity &&
            autoRotateSpeed < double.infinity),
        assert(dragSensitivity > 0 && dragSensitivity < double.infinity),
        assert(
            scrollWheelSensitivity == null ||
                (scrollWheelSensitivity > 0 &&
                    scrollWheelSensitivity < double.infinity),
            'scrollWheelSensitivity must be positive and finite'),
        assert(friction > 0 && friction < 1);

  /// Creates a wheel whose items are built on demand.
  const MerryGoRoundCarousel.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.itemDependsOnDepth = true,
    this.controller,
    this.initialIndex = 0,
    this.radius,
    this.itemKey,
    this.itemChangeDuration = const Duration(milliseconds: 400),
    this.visibleItemCount,
    this.itemSpacing = 1.6,
    this.itemSize = const Size(110, 150),
    this.tilt = 0.25,
    this.backScale = 0.55,
    this.backOpacity = 0.55,
    this.faceOutward = true,
    this.perspective = 0.0015,
    this.autoRotate = false,
    this.autoRotateSpeed = 0.35,
    this.autoRotateResumeDelay = const Duration(seconds: 2),
    this.enableDrag = true,
    this.dragSensitivity = 1.0,
    this.scrollBehavior = MerryGoRoundScrollBehavior.always,
    this.scrollWheelSensitivity,
    this.enableKeyboard = true,
    this.snapToItem = true,
    this.friction = 0.08,
    this.snapSpring,
    this.axis = Axis.horizontal,
    this.rotateOnTap = true,
    this.tapAnimationDuration = const Duration(milliseconds: 500),
    this.onIndexChanged,
    this.onSelectedItemChanged,
    this.onItemTap,
    this.onDragStart,
    this.onDragEnd,
    this.center,
    this.addRepaintBoundaries = true,
    this.semanticLabel,
    this.semanticValueBuilder = _defaultSemanticValue,
    this.showFocusHighlight = true,
    this.focusDecoration,
  })  : assert(itemCount >= 0),
        assert(initialIndex >= 0),
        assert(visibleItemCount == null || visibleItemCount >= 3,
            'visibleItemCount must be at least 3'),
        assert((radius ?? 1) > 0 && (radius ?? 1) < double.infinity),
        assert(itemSpacing > 0 && itemSpacing < double.infinity),
        assert(tilt >= 0 && tilt < double.infinity),
        assert(backScale > 0 && backScale <= 1),
        assert(backOpacity >= 0 && backOpacity <= 1),
        assert(perspective >= 0 && perspective < double.infinity),
        assert(autoRotateSpeed > -double.infinity &&
            autoRotateSpeed < double.infinity),
        assert(dragSensitivity > 0 && dragSensitivity < double.infinity),
        assert(
            scrollWheelSensitivity == null ||
                (scrollWheelSensitivity > 0 &&
                    scrollWheelSensitivity < double.infinity),
            'scrollWheelSensitivity must be positive and finite'),
        assert(friction > 0 && friction < 1);

  /// Number of items on the wheel.
  final int itemCount;

  /// Builds each item. See [MerryGoRoundItemBuilder].
  final MerryGoRoundItemBuilder itemBuilder;

  /// Whether [itemBuilder] uses its `depth` argument.
  ///
  /// The ring moves every item on every frame while it turns. When this is
  /// true (the default), [itemBuilder] is called for every item on every
  /// frame so items can follow their depth. Set it to false when items look
  /// the same wherever they are on the ring: each item is then built once
  /// and reused while the ring turns, and only rebuilt when this widget is
  /// rebuilt or an inherited widget it uses (such as the theme) changes.
  /// The `depth` passed is then the item's depth when it was built.
  ///
  /// Only the [MerryGoRoundCarousel.builder] constructor has this setting;
  /// `children` are reused automatically.
  final bool itemDependsOnDepth;

  /// Optional controller for programmatic rotation.
  final MerryGoRoundController? controller;

  /// Item at the front on first build (ignored when [controller] is given;
  /// use [MerryGoRoundController.initialIndex] instead).
  final int initialIndex;

  /// Identifies the item at an index, for example by its database id. Each
  /// item needs a different key with a working `==` and `hashCode`.
  ///
  /// With keys, the wheel follows items instead of positions when the list
  /// changes: the front item stays at the front when others are added,
  /// removed or reordered, stateful items keep their state, and items move,
  /// fade in and fade out to their new places (see [itemChangeDuration]). If
  /// the front item itself is removed, the nearest remaining one takes its
  /// place. A turn in progress carries on to the item it was heading for.
  ///
  /// [onIndexChanged] is called after the change if the front item has a new
  /// index, or is a different item.
  ///
  /// ```dart
  /// MerryGoRoundCarousel.builder(
  ///   itemCount: products.length,
  ///   itemKey: (index) => products[index].id,
  ///   itemBuilder: (context, index, depth) => ProductCard(products[index]),
  /// )
  /// ```
  ///
  /// When null (the default), the wheel stays on the same index, and changes
  /// are not animated.
  final Object Function(int index)? itemKey;

  /// How long items take to move, fade in and fade out when the list changes.
  /// Only used with [itemKey]. [Duration.zero], or reduced motion, applies
  /// changes at once.
  final Duration itemChangeDuration;

  /// The most items on the ring at a time, for long lists. At least 3.
  ///
  /// The ring then has this many places. Items further away are not built,
  /// and swap in and out at the very back of the ring as it turns, so a list
  /// of hundreds costs the same as a short one. An odd number looks best:
  /// with an even one, the place at the very back is empty at rest.
  ///
  /// An item that leaves the ring loses its state. Screen readers can still
  /// step through every item.
  ///
  /// When null (the default), every item is on the ring.
  final int? visibleItemCount;

  /// Radius of the ring in logical pixels.
  ///
  /// When null, the radius is worked out from [itemCount], [itemSize] and
  /// [itemSpacing], and shrunk if needed so the ring fits the available
  /// width. This keeps the ring a sensible size on tablets and desktop
  /// browsers instead of stretching across the whole screen.
  final double? radius;

  /// Space reserved for each item around the ring, as a multiple of
  /// `itemSize.width`. Only used when [radius] is null. Larger values spread
  /// the items out (a bigger ring); smaller values pack them together.
  final double itemSpacing;

  /// Size of each item before depth scaling.
  final Size itemSize;

  /// How much the ring is viewed from above. `0` is a flat side view; larger
  /// values push front items down and back items up.
  final double tilt;

  /// Scale of the item at the very back (the front item is always `1.0`).
  final double backScale;

  /// Opacity of the item at the very back (the front item is always `1.0`).
  ///
  /// With 1, items don't fade, which is noticeably cheaper to paint: a faded
  /// item needs a layer of its own.
  final double backOpacity;

  /// Whether items turn in 3D to follow the curve of the ring.
  final bool faceOutward;

  /// Strength of the 3D perspective used when [faceOutward] is true.
  final double perspective;

  /// Whether the wheel keeps turning on its own.
  final bool autoRotate;

  /// Speed of automatic rotation, in radians per second. Negative values
  /// turn the other way.
  final double autoRotateSpeed;

  /// How long automatic rotation waits after the user lets go.
  final Duration autoRotateResumeDelay;

  /// Whether the user can spin the wheel with a swipe along [axis].
  final bool enableDrag;

  /// Multiplier applied to drag distance, fling speed and scroll-wheel
  /// distance.
  final double dragSensitivity;

  /// Which mouse-wheel and trackpad scrolls over the carousel rotate it
  /// (useful on web and desktop). The carousel snaps once scrolling stops.
  ///
  /// Scrolls the carousel doesn't handle go to the enclosing scroll view, if
  /// any. Inside a vertically scrolling page,
  /// [MerryGoRoundScrollBehavior.horizontalOnly] lets the mouse wheel keep
  /// scrolling the page while sideways scrolls (and Shift + wheel) turn the
  /// carousel.
  final MerryGoRoundScrollBehavior scrollBehavior;

  /// Multiplier applied to mouse-wheel and trackpad scroll distance.
  ///
  /// When null, [dragSensitivity] is used. A mouse wheel moves in large
  /// steps (about 100 px per notch) while a trackpad sends many small ones,
  /// so this lets you tune scrolling without changing how dragging feels.
  final double? scrollWheelSensitivity;

  /// Whether the arrow keys (left and right, or up and down for a vertical
  /// [axis]) rotate the carousel once it has focus. The carousel takes focus when it is clicked or tapped.
  final bool enableKeyboard;

  /// Whether the wheel settles with an item exactly at the front.
  final bool snapToItem;

  /// Fraction of fling speed kept after one second (smaller stops sooner).
  final double friction;

  /// Spring used to settle onto an item after a drag or fling, when
  /// [snapToItem] is true.
  ///
  /// When null, the wheel decelerates onto the item along a curve. With a
  /// spring the wheel keeps the speed it was released with and settles
  /// physically: an underdamped spring (for example
  /// `SpringDescription.withDampingRatio(mass: 1, stiffness: 200, ratio: 0.6)`)
  /// overshoots and bounces back, a critically damped one doesn't.
  final SpringDescription? snapSpring;

  /// The direction the ring turns in.
  ///
  /// [Axis.horizontal] (the default) is a carousel: items go round a
  /// vertical pole, and the user swipes left and right. [Axis.vertical] is a
  /// drum: items go round a horizontal axle, the user swipes up and down,
  /// and the up and down arrow keys turn it. [tilt] then views the ring
  /// from the side instead of from above.
  final Axis axis;

  /// Whether tapping an item rotates it to the front.
  final bool rotateOnTap;

  /// Duration of the tap-to-front rotation.
  final Duration tapAnimationDuration;

  /// Called whenever a different item becomes the front item, including
  /// items that only pass the front while the wheel is spinning.
  ///
  /// For work that should only happen once the user has made a choice (such
  /// as loading details for the selected item), use [onSelectedItemChanged].
  final ValueChanged<int>? onIndexChanged;

  /// Called when the wheel comes to rest with a different item at the front
  /// than the last time it was at rest.
  ///
  /// Unlike [onIndexChanged], this is not called for items that only pass the
  /// front during a spin. While the wheel is turning on its own
  /// ([autoRotate]) it is never at rest, so this is not called until
  /// automatic rotation pauses.
  final ValueChanged<int>? onSelectedItemChanged;

  /// Called when an item is tapped, and when Enter or Space is pressed while
  /// the carousel has focus (with the front item's index).
  final ValueChanged<int>? onItemTap;

  /// Called when the user starts dragging the wheel.
  final VoidCallback? onDragStart;

  /// Called when the user lets go of the wheel (or the drag is cancelled).
  final VoidCallback? onDragEnd;

  /// Optional widget drawn in the middle of the ring (the "pole"), between
  /// the back half and the front half of the items.
  final Widget? center;

  /// Whether to wrap each item in a [RepaintBoundary].
  ///
  /// The wheel moves every item on every animation frame, but the items'
  /// contents rarely change. A repaint boundary lets Flutter reuse each
  /// item's painting while it moves. Set to false for very simple items.
  final bool addRepaintBoundaries;

  /// Label read by screen readers for the carousel as a whole, for example
  /// "Destinations".
  final String? semanticLabel;

  /// Builds the position text read by screen readers, such as "3 of 8".
  /// Override it to translate the text.
  final MerryGoRoundSemanticValueBuilder semanticValueBuilder;

  /// Whether to draw [focusDecoration] around the front item while the
  /// carousel has keyboard focus.
  ///
  /// The outline only appears for keyboard use: after tabbing to the
  /// carousel, or once a key is pressed while it has focus. Clicking or
  /// tapping it doesn't draw the outline (like the CSS `:focus-visible`
  /// rule). It marks the item that Enter or Space activates.
  final bool showFocusHighlight;

  /// Decoration painted over the front item while the carousel shows its
  /// keyboard focus highlight (see [showFocusHighlight]).
  ///
  /// When null, a 3 px rounded border is used, in the ambient
  /// [DefaultSelectionStyle.cursorColor] (the theme's primary colour inside
  /// a `MaterialApp`) or blue if there is none.
  final Decoration? focusDecoration;

  @override
  State<MerryGoRoundCarousel> createState() => _MerryGoRoundCarouselState();
}

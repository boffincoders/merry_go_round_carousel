import 'dart:math' as math;

import 'package:expandable_animation/expandable_animation.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import 'card_carousel.dart';
import 'card_style.dart';
import 'merry_go_round_carousel.dart';

/// A quarter turn, used by the viewer's rotate button.
const double _kQuarterTurn = math.pi / 2;

/// How long the rotate button's turn takes.
const Duration _kRotateDuration = Duration(milliseconds: 250);

/// Size of the viewer's toolbar buttons.
const double _kButtonSize = 44;

/// Builds what a card shows while its image loads.
typedef MerryGoRoundImageLoadingBuilder = Widget Function(
  BuildContext context,
  int index,
);

/// Builds what a card shows when its image fails to load.
typedef MerryGoRoundImageErrorBuilder = Widget Function(
  BuildContext context,
  int index,
  Object error,
);

/// A ring of images with a built-in full-screen viewer.
///
/// Tap the front image (or swipe it up) and it expands into a viewer where
/// you can pinch to zoom, pan, rotate with two fingers or the rotate button,
/// double-tap to zoom, and swipe sideways to the other images. Drag down,
/// press back or Escape, or tap the close button to return; if you swiped
/// to another image, the ring turns to it.
///
/// ```dart
/// MerryGoRoundImageCarousel(
///   images: const [
///     AssetImage('assets/beach.jpg'),
///     AssetImage('assets/forest.jpg'),
///     NetworkImage('https://example.com/city.jpg'),
///   ],
///   semanticLabels: const ['Beach', 'Forest', 'City'],
///   autoRotate: true,
/// )
/// ```
///
/// Images are loaded ahead of time when the carousel is first shown, so
/// they are ready when they come round to the front.
class MerryGoRoundImageCarousel extends StatefulWidget {
  /// Creates an image carousel for [images].
  const MerryGoRoundImageCarousel({
    super.key,
    required this.images,
    this.semanticLabels,
    this.imageKeys,
    this.itemChangeDuration = const Duration(milliseconds: 400),
    this.visibleItemCount,
    this.fit = BoxFit.cover,
    this.resizeCardImages = true,
    this.style = defaultStyle,
    this.frontStyle,
    this.loadingBuilder,
    this.errorBuilder,
    this.viewerBackgroundColor = const Color(0xFF000000),
    this.maxScale = 4,
    this.enableRotation = true,
    this.showThumbnails = false,
    this.snapshotTransitions = false,
    this.physics,
    this.controller,
    this.initialIndex = 0,
    this.itemSize = const Size(140, 190),
    this.radius,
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
    this.onIndexChanged,
    this.onSelectedItemChanged,
  })  : assert(
          semanticLabels == null || semanticLabels.length == images.length,
          'semanticLabels must have one label per image.',
        ),
        assert(
          imageKeys == null || imageKeys.length == images.length,
          'imageKeys must have one key per image.',
        ),
        assert(maxScale >= 1, 'maxScale must be at least 1.');

  /// The style used when none is given: rounded corners and a soft shadow.
  static const MerryGoRoundCardStyle defaultStyle = MerryGoRoundCardStyle(
    backgroundColor: Color(0xFF202020),
    boxShadow: [
      BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 6)),
    ],
  );

  /// The images, one card each. Any [ImageProvider] works: assets, network
  /// images, files or memory.
  final List<ImageProvider> images;

  /// A description of each image for screen readers, in the same order as
  /// [images].
  final List<String>? semanticLabels;

  /// What identifies each image, in the same order as [images]: for example
  /// database ids or URLs. Each one must be different.
  ///
  /// The ring, the thumbnails and the open viewer then follow their image
  /// when [images] changes, and the change is animated. See
  /// [MerryGoRoundCarousel.itemKey].
  final List<Object>? imageKeys;

  /// How long cards take to move, fade in and fade out when [images]
  /// changes. See [MerryGoRoundCarousel.itemChangeDuration].
  final Duration itemChangeDuration;

  /// The most cards on the ring at a time, for large albums. Images are then
  /// loaded as they come round from the back instead of all at the start,
  /// and the viewer can still swipe through all of them. See
  /// [MerryGoRoundCarousel.visibleItemCount].
  final int? visibleItemCount;

  /// How each image fills its card. The viewer always shows the whole image.
  /// Defaults to [BoxFit.cover].
  final BoxFit fit;

  /// Whether the ring decodes its images at card size instead of full size.
  ///
  /// When true (the default), each card's image is decoded to fit a square
  /// twice the card's longest side, in physical pixels, which covers the
  /// card at any usual aspect ratio. A 12-megapixel photo then takes about
  /// 4 MB of memory on the ring instead of about 48 MB. Only these small
  /// versions are loaded ahead of time; the viewer loads an image at full
  /// size when it opens (and the images on either side of it), showing the
  /// small version until then. Set it to false to show the original images
  /// on the ring too.
  final bool resizeCardImages;

  /// The look of the cards. Defaults to [defaultStyle].
  final MerryGoRoundCardStyle style;

  /// The look of the card at the front. Defaults to [style].
  final MerryGoRoundCardStyle? frontStyle;

  /// What a card shows while its image loads. Defaults to the card's
  /// background.
  final MerryGoRoundImageLoadingBuilder? loadingBuilder;

  /// What a card shows when its image fails to load. Defaults to the card's
  /// background.
  final MerryGoRoundImageErrorBuilder? errorBuilder;

  /// The viewer's background. Defaults to black.
  final Color viewerBackgroundColor;

  /// How far the viewer can zoom in. Defaults to 4.
  final double maxScale;

  /// Whether images can be rotated in the viewer, with two fingers or the
  /// rotate button. Defaults to `true`.
  final bool enableRotation;

  /// Whether a bar of thumbnails is shown under the ring. Defaults to
  /// `false`.
  final bool showThumbnails;

  /// Whether the card and the viewer are drawn from snapshots while they
  /// morph. See [MerryGoRoundCardCarousel.snapshotTransitions].
  final bool snapshotTransitions;

  /// Spring physics for opening and closing the viewer.
  final ExpandableAnimationPhysics? physics;

  /// Controls the ring from outside.
  final MerryGoRoundController? controller;

  /// The image at the front when the carousel is first built, if there is
  /// no [controller].
  final int initialIndex;

  /// The size of each card at the front of the ring.
  final Size itemSize;

  /// The ring's radius. See [MerryGoRoundCarousel.radius].
  final double? radius;

  /// How much the ring is seen from above.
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

  /// Whether the ring turns on its own. It stops while the viewer is open.
  final bool autoRotate;

  /// The auto-rotation speed in radians per second. Positive values move
  /// forwards through [images], like
  /// [MerryGoRoundCardCarousel.autoRotateSpeed].
  final double autoRotateSpeed;

  /// A widget in the middle of the ring.
  final Widget? center;

  /// What screen readers call the carousel, for example "Photos".
  final String? semanticLabel;

  /// Which mouse-wheel and trackpad scrolls turn the ring.
  final MerryGoRoundScrollBehavior scrollBehavior;

  /// Called when a different image reaches the front, also during a spin.
  final ValueChanged<int>? onIndexChanged;

  /// Called when the ring comes to rest on a different image.
  final ValueChanged<int>? onSelectedItemChanged;

  @override
  State<MerryGoRoundImageCarousel> createState() =>
      _MerryGoRoundImageCarouselState();
}

class _MerryGoRoundImageCarouselState extends State<MerryGoRoundImageCarousel> {
  MerryGoRoundController? _ownedController;
  List<ImageProvider>? _precached;

  /// The image the viewer showed last, so the ring can turn to it when the
  /// viewer closes.
  int? _viewed;

  MerryGoRoundController get _controller =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController =
          MerryGoRoundController(initialIndex: widget.initialIndex);
    }
  }

  @override
  void didUpdateWidget(MerryGoRoundImageCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null) {
        _ownedController =
            MerryGoRoundController(initialIndex: _controller.currentIndex);
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
    }
  }

  /// The images the ring shows: resized versions of [widget.images], for
  /// [_cardSize].
  List<ImageProvider> _cardImages = const [];
  int? _cardSize;

  /// The images the ring shows, decoded at card size when
  /// `resizeCardImages` is on.
  List<ImageProvider> _resolveCardImages() {
    final images = widget.images;
    int? size;
    if (widget.resizeCardImages) {
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
      final side = math.max(widget.itemSize.width, widget.itemSize.height);
      size = (side * dpr * 2).ceil();
    }
    if (identical(_precached, images) && size == _cardSize) {
      return _cardImages;
    }
    _precached = images;
    _cardSize = size;
    _cardImages = [
      for (final image in images)
        size == null
            ? image
            : ResizeImage(
                image,
                width: size,
                height: size,
                policy: ResizeImagePolicy.fit,
              ),
    ];
    // With a limited ring, cards load as they come round from the back.
    if (widget.visibleItemCount != null) return _cardImages;
    for (final image in _cardImages) {
      // Failures show up in the card's errorBuilder; don't report them twice.
      precacheImage(image, context, onError: (_, __) {});
    }
    return _cardImages;
  }

  /// Loads the full-size images around [index] for the viewer.
  void _precacheViewer(int index) {
    if (!widget.resizeCardImages) return;
    final n = widget.images.length;
    for (final i in {index - 1, index + 1}) {
      if (i < 0 || i >= n) continue;
      precacheImage(widget.images[i], context, onError: (_, __) {});
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  String? _label(int index) => widget.semanticLabels?[index];

  Widget _buildImage(BuildContext context, int index, BoxFit fit) {
    // A viewer that is closing because its image was removed.
    if (index >= _cardImages.length) return const SizedBox.expand();
    return Image(
      image: _cardImages[index],
      fit: fit,
      semanticLabel: _label(index),
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, synchronous) {
        if (frame != null || synchronous) return child;
        return widget.loadingBuilder?.call(context, index) ??
            const SizedBox.expand();
      },
      errorBuilder: (context, error, _) =>
          widget.errorBuilder?.call(context, index, error) ??
          const SizedBox.expand(),
    );
  }

  /// The full-size image for the viewer, showing the card's image until it
  /// has loaded.
  Widget _buildViewerImage(BuildContext context, int index) {
    if (!widget.resizeCardImages || index >= widget.images.length) {
      return _buildImage(context, index, BoxFit.contain);
    }
    return Image(
      image: widget.images[index],
      fit: BoxFit.contain,
      semanticLabel: _label(index),
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, synchronous) {
        if (frame != null || synchronous) return child;
        return _buildImage(context, index, BoxFit.contain);
      },
      errorBuilder: (context, error, _) =>
          _buildImage(context, index, BoxFit.contain),
    );
  }

  @override
  Widget build(BuildContext context) {
    _resolveCardImages();
    return MerryGoRoundCardCarousel<ImageProvider>(
      items: widget.images,
      itemKey: widget.imageKeys == null
          ? null
          : (image, index) => widget.imageKeys![index],
      itemChangeDuration: widget.itemChangeDuration,
      visibleItemCount: widget.visibleItemCount,
      controller: _controller,
      style: widget.style,
      frontStyle: widget.frontStyle,
      expandedColor: widget.viewerBackgroundColor,
      physics: widget.physics,
      snapshotTransitions: widget.snapshotTransitions,
      itemSize: widget.itemSize,
      radius: widget.radius,
      tilt: widget.tilt,
      backOpacity: widget.backOpacity,
      axis: widget.axis,
      snapSpring: widget.snapSpring,
      focusDecoration: widget.focusDecoration,
      autoRotate: widget.autoRotate,
      autoRotateSpeed: widget.autoRotateSpeed,
      center: widget.center,
      semanticLabel: widget.semanticLabel,
      scrollBehavior: widget.scrollBehavior,
      onIndexChanged: widget.onIndexChanged,
      onSelectedItemChanged: widget.onSelectedItemChanged,
      onExpanded: (index) => _viewed = index,
      onCollapsed: (index) {
        final viewed = _viewed;
        _viewed = null;
        if (viewed != null && viewed != index && mounted) {
          _controller.animateToIndex(viewed);
        }
      },
      thumbnailBuilder: widget.showThumbnails
          ? (context, image, index, selected) => _Thumbnail(
                selected: selected,
                child: _buildImage(context, index, BoxFit.cover),
              )
          : null,
      cardDependsOnDepth: false,
      cardBuilder: (context, image, index, depth) =>
          _buildImage(context, index, widget.fit),
      detailBuilder: (context, image, index) => _ImageViewer(
        count: widget.images.length,
        imageKeys: widget.imageKeys,
        initialIndex: index,
        background: widget.viewerBackgroundColor,
        maxScale: widget.maxScale,
        enableRotation: widget.enableRotation,
        onPageChanged: (page) {
          _viewed = page;
          _precacheViewer(page);
        },
        onOpen: _precacheViewer,
        imageBuilder: _buildViewerImage,
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = DefaultSelectionStyle.of(context).cursorColor ??
        const Color(0xFF1E88E5);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(
          color: selected ? color : const Color(0x00000000),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(2),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(7)),
        child: Opacity(opacity: selected ? 1 : 0.6, child: child),
      ),
    );
  }
}

/// The full-screen viewer: one zoomable, rotatable page per image.
class _ImageViewer extends StatefulWidget {
  const _ImageViewer({
    required this.count,
    required this.imageKeys,
    required this.initialIndex,
    required this.background,
    required this.maxScale,
    required this.enableRotation,
    required this.onPageChanged,
    required this.onOpen,
    required this.imageBuilder,
  });

  final int count;
  final List<Object>? imageKeys;
  final int initialIndex;
  final Color background;
  final double maxScale;
  final bool enableRotation;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onOpen;
  final Widget Function(BuildContext context, int index) imageBuilder;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  late PageController _pages = PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    widget.onOpen(widget.initialIndex);
  }

  @override
  void didUpdateWidget(_ImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.imageKeys;
    final now = widget.imageKeys;
    if (before == null || now == null || listEquals(before, now)) return;
    // Keep each image's zoom and rotation.
    final rotatables = <int, GlobalKey<_RotatableState>>{};
    _rotatables.forEach((i, key) {
      final to = i < before.length ? now.indexOf(before[i]) : -1;
      if (to >= 0) rotatables[to] = key;
    });
    _rotatables
      ..clear()
      ..addAll(rotatables);
    // Stay on the image being looked at. A new page view starts on the right
    // page; jumping would show the wrong image for a frame.
    final page = _page < before.length ? now.indexOf(before[_page]) : -1;
    if (page < 0 || page == _page) return;
    final old = _pages;
    _pages = PageController(initialPage: page);
    _page = page;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.dispose();
      if (mounted) widget.onPageChanged(page);
    });
  }

  /// Fingers on the viewer. With two or more it is a pinch or a twist, so
  /// the pages must not scroll (they would win the gesture otherwise).
  int _pointers = 0;
  final Map<int, GlobalKey<_RotatableState>> _rotatables = {};

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _close() => ExpandableAnimation.maybeOf(context)?.collapse();

  void _pointerDown(PointerDownEvent _) {
    _pointers++;
    if (_pointers == 2) setState(() {});
  }

  void _pointerUp(PointerEvent _) {
    _pointers = _pointers > 0 ? _pointers - 1 : 0;
    if (_pointers == 1) setState(() {});
    if (_pointers == 0) _settlePage();
  }

  /// A swipe cut short by a second finger can leave the pages between two
  /// images; finish it on the nearest one.
  void _settlePage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients || _zoomed) return;
      final page = _pages.page;
      if (page == null) return;
      final target = page.round();
      if ((page - target).abs() > 0.001 &&
          !_pages.position.isScrollingNotifier.value) {
        _pages.animateToPage(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rotateKey = _rotatables.putIfAbsent(_page, GlobalKey.new);
    return ColoredBox(
      color: widget.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: _pointerDown,
            onPointerUp: _pointerUp,
            onPointerCancel: _pointerUp,
            child: PageView.builder(
              key: ObjectKey(_pages),
              controller: _pages,
              // While zoomed in, a sideways drag pans the image; with two
              // fingers down it is a pinch or a twist.
              physics: _zoomed || _pointers >= 2
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: widget.count,
              onPageChanged: (page) {
                setState(() {
                  _page = page;
                  _zoomed = false;
                });
                widget.onPageChanged(page);
              },
              itemBuilder: (context, i) => _Rotatable(
                key: _rotatables.putIfAbsent(i, GlobalKey.new),
                enabled: widget.enableRotation,
                child: ExpandableAnimationZoomable(
                  maxScale: widget.maxScale,
                  onScaleChanged: (scale) {
                    final zoomed = scale > 1.01;
                    if (zoomed != _zoomed && i == _page) {
                      setState(() => _zoomed = zoomed);
                    }
                  },
                  child: Center(child: widget.imageBuilder(context, i)),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    _ViewerButton(
                      label: 'Close image viewer',
                      painter: const _CloseIconPainter(),
                      onTap: _close,
                    ),
                    Expanded(
                      child: Text(
                        '${_page + 1} / ${widget.count}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.enableRotation)
                      _ViewerButton(
                        label: 'Rotate image',
                        painter: const _RotateIconPainter(),
                        onTap: () => rotateKey.currentState?.rotateQuarter(),
                      )
                    else
                      const SizedBox(width: _kButtonSize),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rotates [child] with a two-finger twist, or a quarter turn at a time
/// from [rotateQuarter].
///
/// It watches raw pointers instead of joining the gesture arena, so pinch
/// to zoom, panning and drag-to-dismiss keep working underneath.
class _Rotatable extends StatefulWidget {
  const _Rotatable({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_Rotatable> createState() => _RotatableState();
}

class _RotatableState extends State<_Rotatable>
    with SingleTickerProviderStateMixin {
  final Map<int, Offset> _pointers = {};
  double _angle = 0;
  double? _twistStart;
  double _angleAtTwistStart = 0;
  late final AnimationController _turn = AnimationController(
      vsync: this, duration: _kRotateDuration)
    ..addListener(() => setState(() => _angle = _turnTween.evaluate(_turn)));
  Tween<double> _turnTween = Tween<double>(begin: 0, end: 0);

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  /// Turns the image a quarter turn clockwise.
  void rotateQuarter() {
    final from = _angle;
    // Quick taps add up: count from where a running turn is heading. Land on
    // a multiple of a quarter turn even after a free twist.
    final base = _turn.isAnimating ? _turnTween.end! : from;
    final to = ((base / _kQuarterTurn + 1e-6).floor() + 1) * _kQuarterTurn;
    _turnTween = Tween<double>(begin: from, end: to);
    _turn.forward(from: 0);
  }

  double? _twist() {
    if (_pointers.length != 2) return null;
    final points = _pointers.values.toList();
    final d = points[1] - points[0];
    return math.atan2(d.dy, d.dx);
  }

  void _down(PointerDownEvent event) {
    _pointers[event.pointer] = event.position;
    _startTwist();
  }

  void _startTwist() {
    _twistStart = _twist();
    _angleAtTwistStart = _angle;
    if (_twistStart != null) _turn.stop();
  }

  void _move(PointerEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.position;
    final start = _twistStart;
    final now = _twist();
    if (start == null || now == null) return;
    setState(() => _angle = _angleAtTwistStart + (now - start));
  }

  void _up(PointerEvent event) {
    _pointers.remove(event.pointer);
    _startTwist();
  }

  @override
  Widget build(BuildContext context) {
    final rotated = Transform.rotate(angle: _angle, child: widget.child);
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: rotated,
    );
  }
}

class _ViewerButton extends StatelessWidget {
  const _ViewerButton({
    required this.label,
    required this.painter,
    required this.onTap,
  });

  final String label;
  final CustomPainter painter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: _kButtonSize,
          height: _kButtonSize,
          decoration: const BoxDecoration(
            color: Color(0x66000000),
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(13),
          child: CustomPaint(painter: painter),
        ),
      ),
    );
  }
}

final Paint _iconPaint = Paint()
  ..color = const Color(0xFFFFFFFF)
  ..strokeWidth = 2.2
  ..strokeCap = StrokeCap.round
  ..style = PaintingStyle.stroke;

class _CloseIconPainter extends CustomPainter {
  const _CloseIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), _iconPaint)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), _iconPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RotateIconPainter extends CustomPainter {
  const _RotateIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    // Three quarters of a circle, then an arrow head at its end.
    canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.85), -math.pi / 2,
        math.pi * 1.5, false, _iconPaint);
    final tip = Offset(c.dx - r * 0.85, c.dy);
    canvas
      ..drawLine(tip, tip + Offset(-r * 0.35, r * 0.35), _iconPaint)
      ..drawLine(tip, tip + Offset(r * 0.35, r * 0.35), _iconPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

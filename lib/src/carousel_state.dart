part of 'merry_go_round_carousel.dart';

/// Lifecycle, animation and auto-rotation for [MerryGoRoundCarousel].
///
/// Input handling lives in `carousel_input.dart` and drawing in
/// `carousel_layout.dart`, as private extensions on this class.
class _MerryGoRoundCarouselState extends State<MerryGoRoundCarousel>
    with TickerProviderStateMixin {
  late final AnimationController _anim;
  Ticker? _autoTicker;
  Duration? _lastElapsed;
  Timer? _resumeTimer;
  bool _dragging = false;
  bool _interactionPause = false;
  bool _userPaused = false;
  int _lastIndex = 0;
  double _effectiveRadius = 150;
  double? _pendingTarget;
  Timer? _scrollEndTimer;
  final FocusNode _focusNode = FocusNode(debugLabel: 'MerryGoRoundCarousel');

  /// Items built once and reused while the ring turns, when
  /// `itemDependsOnDepth` is false.
  final Map<int, Widget> _itemCache = <int, Widget>{};

  /// Front item the last time the wheel was at rest.
  int _settledIndex = 0;

  /// The platform asked for reduced motion (MediaQuery.disableAnimations).
  bool _reduceMotion = false;

  /// A screen reader or similar service is in use.
  bool _accessibleNavigation = false;

  /// The carousel has keyboard focus.
  bool _hasFocus = false;

  /// The user is navigating with a keyboard rather than touch or a mouse,
  /// so focus should be drawn.
  bool _keyboardMode = false;

  /// Focus came from a click or tap and no key has been pressed since.
  ///
  /// Mouse clicks don't switch [FocusManager.highlightMode] away from
  /// traditional on desktop and web, so this keeps a click from drawing the
  /// outline (like the CSS `:focus-visible` rule).
  bool _focusFromPointer = false;

  /// Whether the front item gets the focus outline right now.
  bool get _showFocus =>
      widget.showFocusHighlight &&
      _hasFocus &&
      _keyboardMode &&
      !_focusFromPointer;

  /// Identifies each item (`itemKey`), or null when items have no keys.
  List<Object>? _keys;

  /// What each item with a key showed last, for fading out removed items.
  final Map<Object, Widget> _shown = <Object, Widget>{};

  /// Runs from 0 to 1 while items move to their places in a changed list.
  late final AnimationController _change;
  _ItemChange? _itemChange;

  /// The angle between neighbouring items.
  double get _step => _stepOf(widget);

  /// The angle that takes the wheel through every item once: a full turn,
  /// unless `visibleItemCount` shows only some of them at a time.
  double get _lap => widget.itemCount == 0 ? _twoPi : _step * widget.itemCount;
  double get _angle => _anim.value;

  int get _frontIndex {
    final n = widget.itemCount;
    if (n == 0) return 0;
    return (-_angle / _step).round() % n;
  }

  double _snapped(double angle) => (angle / _step).round() * _step;

  bool get _isAutoRotating =>
      _autoTicker != null && !_interactionPause && !_dragging;

  bool get _isMoving => _dragging || _anim.isAnimating || _isAutoRotating;

  /// Where next/previous count from: the running animation's destination if
  /// there is one, so quick repeated taps each move one more item.
  double _stepBase() => _anim.isAnimating && _pendingTarget != null
      ? _pendingTarget!
      : _snapped(_angle);

  /// Angle that puts [index] at the front, reached the short way round.
  double _targetForIndex(int index) {
    var delta = (-index * _step - _angle) % _lap;
    if (delta > _lap / 2) delta -= _lap;
    return _angle + delta;
  }

  @override
  void initState() {
    super.initState();
    final start = widget.controller?.initialIndex ?? widget.initialIndex;
    _anim = AnimationController.unbounded(vsync: this, value: -start * _step)
      ..addListener(_onAngleChanged);
    _change = AnimationController(vsync: this)
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _itemChange = null;
      });
    _keys = _keysOf(widget);
    widget.controller?._attach(this);
    _lastIndex = _frontIndex;
    _settledIndex = _lastIndex;
    _keyboardMode =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _itemCache.clear();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _accessibleNavigation =
        MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    _syncAutoRotate();
  }

  @override
  void didUpdateWidget(MerryGoRoundCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _itemCache.clear();
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    _handleItemsChanged(oldWidget);
    _syncAutoRotate();
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _scrollEndTimer?.cancel();
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    _focusNode.dispose();
    _autoTicker?.dispose();
    widget.controller?._detach(this);
    _anim.dispose();
    _change.dispose();
    super.dispose();
  }

  /// Moves the wheel without reporting it (during a rebuild).
  void _setAngleSilently(double angle) {
    _anim
      ..removeListener(_onAngleChanged)
      ..value = angle
      ..addListener(_onAngleChanged);
  }

  void _onAngleChanged() {
    setState(() {});
    final index = _frontIndex;
    if (index != _lastIndex) {
      _lastIndex = index;
      widget.onIndexChanged?.call(index);
      widget.controller?._notify();
    }
  }

  // ---- automatic rotation -------------------------------------------------

  void _syncAutoRotate() {
    final shouldRun = widget.autoRotate &&
        !_userPaused &&
        !_reduceMotion &&
        !_accessibleNavigation &&
        widget.itemCount > 0;
    if (shouldRun && _autoTicker == null) {
      _lastElapsed = null;
      _autoTicker = createTicker(_onAutoTick)..start();
    } else if (!shouldRun && _autoTicker != null) {
      _autoTicker!.dispose();
      _autoTicker = null;
    }
  }

  void _onAutoTick(Duration elapsed) {
    final last = _lastElapsed;
    _lastElapsed = elapsed;
    if (last == null) return;
    if (_dragging || _interactionPause || _anim.isAnimating) return;
    final dt = (elapsed - last).inMicroseconds / Duration.microsecondsPerSecond;
    _anim.value += widget.autoRotateSpeed * dt;
  }

  void _setUserPaused(bool paused) {
    _userPaused = paused;
    _syncAutoRotate();
  }

  void _pauseForInteraction() {
    _resumeTimer?.cancel();
    _interactionPause = true;
  }

  void _scheduleResume() {
    // Not after dispose (an animation cancelled by dispose still runs its
    // callbacks), not mid-drag, and not while a newer animation is running:
    // that one schedules the resume when it finishes.
    if (!mounted || _dragging || _anim.isAnimating) return;
    _resumeTimer?.cancel();
    _resumeTimer = Timer(widget.autoRotateResumeDelay, () {
      _interactionPause = false;
    });
  }

  // ---- motion bookkeeping -------------------------------------------------

  /// Stops whatever is moving the wheel and forgets queued navigation.
  ///
  /// Policy: a drag, a scroll-wheel turn, a jump or a change in item count
  /// cancels any running animation and pending next/previous steps. A new
  /// next/previous while one is running is queued on top of it instead (see
  /// [_stepBase]).
  void _stopMotion() {
    _anim.stop();
    _pendingTarget = null;
    _scrollEndTimer?.cancel();
  }

  /// Reports [MerryGoRoundCarousel.onSelectedItemChanged] if the wheel is at
  /// rest with a different item at the front than last time.
  void _maybeSettled() {
    if (!mounted || widget.itemCount == 0 || _isMoving) return;
    if (_scrollEndTimer?.isActive ?? false) return;
    final index = _frontIndex;
    if (index == _settledIndex) return;
    _settledIndex = index;
    widget.onSelectedItemChanged?.call(index);
  }

  // ---- programmatic rotation ----------------------------------------------

  Future<void> _animateTo(double target, Duration duration, Curve curve) {
    // The user's finger wins over programmatic rotation.
    if (_dragging) return Future<void>.value();
    // A scroll that just ended would snap the wheel when its timer fires and
    // replace this animation; this one decides where the wheel goes now.
    _scrollEndTimer?.cancel();
    if (duration == Duration.zero || _reduceMotion) {
      _stopMotion();
      _anim.value = target;
      _maybeSettled();
      return Future<void>.value();
    }
    _pauseForInteraction();
    _pendingTarget = target;
    final future = _anim.animateTo(target, duration: duration, curve: curve);
    future.then((_) => _maybeSettled());
    future.whenCompleteOrCancel(() {
      if (_pendingTarget == target) _pendingTarget = null;
      _scheduleResume();
    });
    return future.orCancel.catchError(
      (Object _) {},
      test: (Object e) => e is TickerCanceled,
    );
  }

  /// Moves [direction] items forward (1) or back (-1). Steps requested while
  /// one is still running are added on top of it.
  Future<void> _stepBy(int direction, Duration duration, Curve curve) {
    // With fewer than two items there is nowhere to go; don't spin a full
    // circle back to the same item.
    if (widget.itemCount < 2) return Future<void>.value();
    return _animateTo(_stepBase() - direction * _step, duration, curve);
  }

  Future<void> _animateToIndex(int index, Duration duration, Curve curve) {
    if (widget.itemCount == 0) return Future<void>.value();
    return _animateTo(
        _targetForIndex(index % widget.itemCount), duration, curve);
  }

  void _jumpToIndex(int index) {
    if (widget.itemCount == 0) return;
    _stopMotion();
    _anim.value = -(index % widget.itemCount) * _step;
    _maybeSettled();
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    final keyboard = mode == FocusHighlightMode.traditional;
    if (keyboard == _keyboardMode) return;
    // Only rebuild when the outline could actually change.
    if (_hasFocus) {
      setState(() => _keyboardMode = keyboard);
    } else {
      _keyboardMode = keyboard;
    }
  }

  void _setHasFocus(bool focused) {
    if (_hasFocus == focused) return;
    setState(() {
      _hasFocus = focused;
      if (!focused) _focusFromPointer = false;
    });
  }

  void _setFocusFromPointer(bool value) {
    if (_focusFromPointer == value) return;
    setState(() => _focusFromPointer = value);
  }

  /// Updates [_dragging] and rebuilds (for the grab / grabbing cursor).
  void _setDragging(bool dragging) {
    if (_dragging == dragging) return;
    setState(() => _dragging = dragging);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: _buildRing);
  }
}

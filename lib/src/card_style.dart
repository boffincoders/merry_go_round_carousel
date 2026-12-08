import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The look of a [MerryGoRoundCard]: background, border, corners and shadow.
///
/// ```dart
/// const style = MerryGoRoundCardStyle(
///   backgroundColor: Color(0xFF3F51B5),
///   borderColor: Color(0x3DFFFFFF),
///   borderWidth: 1.5,
///   borderRadius: BorderRadius.all(Radius.circular(20)),
/// );
///
/// // The card at the front gets a thicker, brighter border.
/// final front = style.copyWith(
///   borderColor: const Color(0xFFFFC107),
///   borderWidth: 4,
/// );
/// ```
@immutable
class MerryGoRoundCardStyle with Diagnosticable {
  /// Creates a card style. Every property is optional.
  const MerryGoRoundCardStyle({
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderWidth = 0,
    this.borderRadius = defaultBorderRadius,
    this.boxShadow,
    this.padding,
    this.clipBehavior = Clip.antiAlias,
  }) : assert(borderWidth >= 0, 'borderWidth must not be negative.');

  /// The corner radius used when none is given: 16 logical pixels.
  static const BorderRadius defaultBorderRadius =
      BorderRadius.all(Radius.circular(16));

  /// The fill behind the card's content. Ignored when [gradient] is set.
  final Color? backgroundColor;

  /// A gradient fill behind the card's content. Takes precedence over
  /// [backgroundColor].
  final Gradient? gradient;

  /// The color of the border. No border is drawn when it is null or
  /// [borderWidth] is 0. The border is drawn inside the card's edge, over the
  /// content, so changing its width never moves the content.
  final Color? borderColor;

  /// The width of the border, in logical pixels. Defaults to 0 (no border).
  final double borderWidth;

  /// The corner radius of the card. Defaults to [defaultBorderRadius].
  final BorderRadius borderRadius;

  /// Shadows cast by the card.
  final List<BoxShadow>? boxShadow;

  /// Space between the card's edge and its content.
  final EdgeInsetsGeometry? padding;

  /// How the content is clipped to the rounded corners. Defaults to
  /// [Clip.antiAlias]; use [Clip.none] when the content never reaches the
  /// corners, to save the cost of clipping.
  final Clip clipBehavior;

  /// The decoration that draws this style.
  BoxDecoration toDecoration() => BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: borderColor == null || borderWidth == 0
            ? null
            : Border.all(color: borderColor!, width: borderWidth),
        boxShadow: boxShadow,
      );

  /// A copy of this style with the given properties replaced.
  MerryGoRoundCardStyle copyWith({
    Color? backgroundColor,
    Gradient? gradient,
    Color? borderColor,
    double? borderWidth,
    BorderRadius? borderRadius,
    List<BoxShadow>? boxShadow,
    EdgeInsetsGeometry? padding,
    Clip? clipBehavior,
  }) {
    return MerryGoRoundCardStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      gradient: gradient ?? this.gradient,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      boxShadow: boxShadow ?? this.boxShadow,
      padding: padding ?? this.padding,
      clipBehavior: clipBehavior ?? this.clipBehavior,
    );
  }

  /// Blends between two styles, for example from the back style to the
  /// front style as a card moves round the ring. `t` is 0 for [a] and 1 for
  /// [b].
  static MerryGoRoundCardStyle lerp(
    MerryGoRoundCardStyle a,
    MerryGoRoundCardStyle b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return MerryGoRoundCardStyle(
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
      gradient: Gradient.lerp(a.gradient, b.gradient, t),
      borderColor: Color.lerp(
        a.borderColor ?? b.borderColor?.withAlpha(0),
        b.borderColor ?? a.borderColor?.withAlpha(0),
        t,
      ),
      borderWidth: a.borderWidth + (b.borderWidth - a.borderWidth) * t,
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      boxShadow: BoxShadow.lerpList(a.boxShadow, b.boxShadow, t),
      padding: EdgeInsetsGeometry.lerp(a.padding, b.padding, t),
      clipBehavior: t < 0.5 ? a.clipBehavior : b.clipBehavior,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MerryGoRoundCardStyle &&
      other.backgroundColor == backgroundColor &&
      other.gradient == gradient &&
      other.borderColor == borderColor &&
      other.borderWidth == borderWidth &&
      other.borderRadius == borderRadius &&
      listEquals(other.boxShadow, boxShadow) &&
      other.padding == padding &&
      other.clipBehavior == clipBehavior;

  @override
  int get hashCode => Object.hash(
        backgroundColor,
        gradient,
        borderColor,
        borderWidth,
        borderRadius,
        boxShadow == null ? null : Object.hashAll(boxShadow!),
        padding,
        clipBehavior,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
          ColorProperty('backgroundColor', backgroundColor, defaultValue: null))
      ..add(DiagnosticsProperty<Gradient>('gradient', gradient,
          defaultValue: null))
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: 0))
      ..add(DiagnosticsProperty<BorderRadius>('borderRadius', borderRadius))
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding,
          defaultValue: null));
  }
}

/// A card drawn with a [MerryGoRoundCardStyle].
///
/// Use it inside any carousel, or let [MerryGoRoundCardCarousel] wrap your
/// content in one for you.
///
/// ```dart
/// MerryGoRoundCard(
///   style: const MerryGoRoundCardStyle(
///     backgroundColor: Color(0xFF00897B),
///     borderColor: Color(0xFFFFFFFF),
///     borderWidth: 2,
///   ),
///   child: const Center(child: Text('Hello')),
/// )
/// ```
class MerryGoRoundCard extends StatelessWidget {
  /// Creates a card that draws [style] behind [child].
  const MerryGoRoundCard({
    super.key,
    this.style = const MerryGoRoundCardStyle(),
    this.child,
  });

  /// The card's background, border, corners and shadow.
  final MerryGoRoundCardStyle style;

  /// The card's content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget content = child ?? const SizedBox.expand();
    if (style.padding != null) {
      content = Padding(padding: style.padding!, child: content);
    }
    if (style.clipBehavior != Clip.none) {
      content = _CardClip(
        borderRadius: style.borderRadius,
        clipBehavior: style.clipBehavior,
        child: content,
      );
    }
    final hasBorder = style.borderColor != null && style.borderWidth > 0;
    // The border is drawn over the content instead of insetting it, so the
    // layout doesn't change when the border width does (for example as a
    // card blends into `frontStyle`): the content doesn't jump, and only
    // painting changes from frame to frame.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.gradient == null ? style.backgroundColor : null,
        gradient: style.gradient,
        borderRadius: style.borderRadius,
        boxShadow: style.boxShadow,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: style.borderRadius,
          border: hasBorder
              ? Border.all(color: style.borderColor!, width: style.borderWidth)
              : null,
        ),
        child: content,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MerryGoRoundCardStyle>('style', style));
  }
}

/// Clips its child to rounded corners when painting and hit testing.
///
/// Unlike [ClipRRect], changing the corners doesn't mark the semantics tree
/// dirty: cards blending into `frontStyle` change their corners every frame
/// while the ring turns, and the rounded clip makes no difference to what a
/// screen reader can reach.
class _CardClip extends SingleChildRenderObjectWidget {
  const _CardClip({
    required this.borderRadius,
    required this.clipBehavior,
    super.child,
  });

  final BorderRadiusGeometry borderRadius;
  final Clip clipBehavior;

  @override
  _RenderCardClip createRenderObject(BuildContext context) => _RenderCardClip(
        borderRadius: borderRadius,
        clipBehavior: clipBehavior,
        textDirection: Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(BuildContext context, _RenderCardClip renderObject) {
    renderObject
      ..borderRadius = borderRadius
      ..clipBehavior = clipBehavior
      ..textDirection = Directionality.maybeOf(context);
  }
}

class _RenderCardClip extends RenderProxyBox {
  _RenderCardClip({
    required BorderRadiusGeometry borderRadius,
    required Clip clipBehavior,
    TextDirection? textDirection,
  })  : _borderRadius = borderRadius,
        _clipBehavior = clipBehavior,
        _textDirection = textDirection;

  BorderRadiusGeometry get borderRadius => _borderRadius;
  BorderRadiusGeometry _borderRadius;
  set borderRadius(BorderRadiusGeometry value) {
    if (value == _borderRadius) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  Clip get clipBehavior => _clipBehavior;
  Clip _clipBehavior;
  set clipBehavior(Clip value) {
    if (value == _clipBehavior) return;
    _clipBehavior = value;
    markNeedsPaint();
  }

  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  RRect get _clip =>
      _borderRadius.resolve(_textDirection).toRRect(Offset.zero & size);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_clip.contains(position)) return false;
    return super.hitTest(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    layer = context.pushClipRRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      _clip,
      super.paint,
      clipBehavior: _clipBehavior,
      oldLayer: layer as ClipRRectLayer?,
    );
  }

  @override
  void dispose() {
    layer = null;
    super.dispose();
  }
}

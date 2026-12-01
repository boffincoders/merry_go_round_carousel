/// A spinning 3D "merry-go-round" carousel widget for Flutter.
///
/// * [MerryGoRoundCarousel]: any widgets on a 3D ring.
/// * [MerryGoRoundCardCarousel]: styled cards whose front card expands into
///   a full-screen detail view.
/// * [MerryGoRoundImageCarousel]: a ring of images with a full-screen
///   viewer (zoom, pan, rotate, swipe between images).
library;

export 'package:expandable_animation/expandable_animation.dart'
    show
        ExpandableAnimation,
        ExpandableAnimationGestureConfig,
        ExpandableAnimationMode,
        ExpandableAnimationPhysics,
        ExpandableAnimationSlot;

export 'src/card_carousel.dart'
    show
        MerryGoRoundCardBuilder,
        MerryGoRoundCardCarousel,
        MerryGoRoundCardCarouselState,
        MerryGoRoundDetailBuilder,
        MerryGoRoundThumbnailBuilder;
export 'src/card_style.dart' show MerryGoRoundCard, MerryGoRoundCardStyle;
export 'src/image_carousel.dart'
    show
        MerryGoRoundImageCarousel,
        MerryGoRoundImageErrorBuilder,
        MerryGoRoundImageLoadingBuilder;
export 'src/merry_go_round_carousel.dart';

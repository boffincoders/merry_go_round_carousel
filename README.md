# Merry-Go-Round Carousel — Flutter 3D circular carousel and image slider

<p align="center">
  <img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/banner.png" alt="Merry-Go-Round Carousel: cards, photos and pickers on a 3D ring in Flutter, by Boffin Coders" width="100%">
</p>

<p align="center">
  <a href="https://github.com/boffincoders/merry_go_round_carousel/actions/workflows/ci.yml"><img src="https://github.com/boffincoders/merry_go_round_carousel/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI build status"></a>
  <a href="https://github.com/boffincoders/merry_go_round_carousel/actions/workflows/pages.yml"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fboffincoders.github.io%2Fmerry_go_round_carousel%2Fcoverage.json" alt="code coverage"></a>
  <a href="https://pub.dev/packages/merry_go_round_carousel"><img src="https://img.shields.io/pub/v/merry_go_round_carousel?color=2563eb" alt="pub.dev version"></a>
  <a href="https://pub.dev/packages/merry_go_round_carousel/score"><img src="https://img.shields.io/pub/points/merry_go_round_carousel?color=d4a012" alt="pub points"></a>
  <a href="https://pub.dev/packages/merry_go_round_carousel/score"><img src="https://img.shields.io/pub/dm/merry_go_round_carousel?color=10b981" alt="monthly downloads"></a>
  <a href="https://github.com/boffincoders/merry_go_round_carousel/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-059669" alt="license: MIT"></a>
  <a href="https://boffincoders.github.io/merry_go_round_carousel/documentation/"><img src="https://img.shields.io/badge/documentation-website-0ea5e9" alt="documentation"></a>
  <a href="https://boffincoders.github.io/merry_go_round_carousel/demo/"><img src="https://img.shields.io/badge/demo-try%20it%20live-6750a4" alt="live demo"></a>
  <a href="https://pub.dev/packages/merry_go_round_carousel/score"><img src="https://img.shields.io/badge/wasm-compatible-654ff0" alt="WASM compatible"></a>
  <a href="https://pub.dev/packages/merry_go_round_carousel"><img src="https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20macos%20%7C%20web%20%7C%20windows%20%7C%20linux-0284c7" alt="platforms: Android, iOS, macOS, web, Windows and Linux"></a>
  <a href="https://boffincoders.github.io/merry_go_round_carousel/examples/"><img src="https://img.shields.io/badge/layouts-3d%20ring%20%7C%20vertical%20wheel%20%7C%20cards%20%7C%20image%20gallery-7c3aed" alt="layouts: 3D ring, vertical wheel, cards and image gallery"></a>
  <a href="https://boffincoders.com"><img src="https://img.shields.io/badge/made%20by-Boffin%20Coders-d4a012" alt="made by Boffin Coders"></a>
</p>

A flat slider shows one item and hides the rest. This Flutter package puts a
small set of widgets on a tilted **3D ring**: people spin it with momentum, an item snaps to
the front, and the ring can turn on its own or stand up as a vertical wheel.

**[▶ Try it live](https://boffincoders.github.io/merry_go_round_carousel/demo/)** ·
**[Docs and examples](https://boffincoders.github.io/merry_go_round_carousel/)** ·
**[FAQ](https://boffincoders.github.io/merry_go_round_carousel/faq/)** ·
**[Compare with CarouselView and PageView](https://boffincoders.github.io/merry_go_round_carousel/compare/)**

| Web / desktop | Mobile |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/demo_web.gif" alt="Flutter 3D circular carousel on the web, turned with the mouse and scroll wheel" width="480"> | <img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/demo_mobile.gif" alt="Flutter 3D rotating carousel on a phone: swipe, tap to front and auto-rotate" width="260"> |

## Quick start

```yaml
dependencies:
  merry_go_round_carousel: ^0.7.0
```

```dart
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

MerryGoRoundCarousel(
  autoRotate: true,
  children: [for (final c in Colors.primaries.take(8)) ColoredBox(color: c)],
);
```

That's a working spinning ring. Read on for the builder, controller and
everything else you can tune.

## Features

- **New in 0.7.0: lists that change** (`itemKey`): the item at the front stays at the front when items are added, removed or reordered, and the others move into place
- **New in 0.7.0: long lists** (`visibleItemCount`): keep a few items on the ring and bring the rest in at the back as it turns
- **New in 0.6.0: vertical rings** (`axis: Axis.vertical`) for drums and pickers, **spring snapping** (`snapSpring`), **cached items** (`itemDependsOnDepth: false`) that skip rebuilding while the ring turns, and **card-size image decoding** in the image carousel
- **New in 0.5.0: `MerryGoRoundCardCarousel`**: styled cards (background, border colour and width, corners, shadow, a separate front-card style) whose front card expands into a full-screen detail page, with shared elements, springs, drag-to-dismiss and a thumbnail bar
- **New in 0.5.0: `MerryGoRoundImageCarousel`**: a ring of images with a built-in viewer: pinch to zoom, pan, rotate, double-tap zoom and swipe between images
- **New in 0.5.0: snapshot transitions** (`snapshotTransitions`) keep expansions smooth with heavy cards
- 3D ring with depth scaling, fading and perspective turning
- Swipe to spin, with friction-based momentum
- Snaps so an item is always exactly at the front (optional)
- Tap any item to rotate it to the front
- Auto-rotate that pauses while the user interacts and resumes afterwards
- `MerryGoRoundController`: `next()`, `previous()`, `animateToIndex()`, `jumpToIndex()`, pause and resume auto-rotate, `isMoving`
- `onSelectedItemChanged` for the item the wheel stops on, separate from `onIndexChanged` for every item that passes the front
- Screen reader support, reduced-motion support, keyboard activation and a
  visible focus outline for keyboard users
- Optional center widget (the "pole"), drawn between the back and front items
- `.builder` constructor that receives each item's `depth` (0 = back, 1 = front) for highlighting
- Works on web and desktop too: mouse drag, mouse wheel / trackpad scrolling, arrow keys and hover cursors
- Plays well inside scrolling pages: choose which wheel scrolls turn the carousel (`scrollBehavior`)
- Ring sizes itself from the number of items, so it doesn't stretch across wide tablet and desktop screens

## Use cases

The carousel works best for a small set of options (roughly 5–12) where picking one
should feel playful. Some places it fits:

- **Onboarding and feature tours**: spin through the app's main features, one card per
  feature, with `autoRotate` turning on its own until the user takes over.
- **Product showcases**: product colours, variants or models in a shop. Use
  `onIndexChanged` to update the price and details under the carousel.
- **Category or mode pickers**: genres in a music or video app, cuisines in a food
  app, or workout types in a fitness app.
- **Kids' apps and games**: choosing a character, vehicle, level or avatar. The
  real merry-go-round look fits these well.
- **Plan and subscription pickers**: put the recommended plan at the front with
  `initialIndex` and let users swipe to compare.
- **Profile and team galleries**: team members, speakers at an event, or contacts,
  with the front card highlighted using the `depth` value from `.builder`.
- **Media covers**: albums, playlists, books or movie posters to browse, with a tap
  to open the one in front (`onItemTap`).
- **Landing pages and portfolios (web)**: an eye-catching hero section for
  projects, case studies or testimonials, with auto-rotate, mouse-wheel and
  keyboard support.
- **Dashboards and kiosks**: an idle display that rotates through highlights,
  promotions or menu items, with the `center` widget as a logo or "pole".

**When to use something else:** if there are many items (dozens or more), or users
need to scan them quickly, a scrolling list, grid, `PageView` or Material
`CarouselView` will serve them better than a wheel.

**Compared with `CarouselView`, `PageView` and a flat slider such as
`carousel_slider`:** those move items along a line, one primary item at a time.
This carousel shows every item at once around a 3D ring, so it suits a small set
of options (about 5–12) where seeing them all matters. The
[comparison](https://boffincoders.github.io/merry_go_round_carousel/compare/)
lists what each one is for. This package supports screen readers, the keyboard
and the mouse wheel.

## Install

```yaml
dependencies:
  merry_go_round_carousel: ^0.7.0
```

or straight from GitHub:

```yaml
dependencies:
  merry_go_round_carousel:
    git: https://github.com/boffincoders/merry_go_round_carousel.git
```

## Usage

```dart
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

final controller = MerryGoRoundController();

MerryGoRoundCarousel.builder(
  controller: controller,
  itemCount: 8,
  itemSize: const Size(110, 140),
  autoRotate: true,
  onIndexChanged: (i) => print('front: $i'),
  center: const MyPole(),
  itemBuilder: (context, index, depth) => MyCard(
    index: index,
    highlighted: depth > 0.97,
  ),
);

// Elsewhere:
controller.next();
controller.animateToIndex(3);
```

Or with a fixed list:

```dart
MerryGoRoundCarousel(children: [a, b, c, d, e]);
```

## Card carousel

<img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/demo_cards.gif" alt="Card carousel: the front card expands into a full-screen page" width="260" align="right">

`MerryGoRoundCardCarousel` draws your items as styled cards and lets the front
card expand into a full-screen page. Tap the front card, swipe it up or press
Enter to open it; drag the page down, press back or Escape to put it back on
the ring. Tapping a side card turns the ring to it first.

```dart
MerryGoRoundCardCarousel<Trip>(
  items: trips,
  autoRotate: true, // pauses while a card is open
  style: const MerryGoRoundCardStyle(
    backgroundColor: Color(0xFF263238),
    borderColor: Color(0x33FFFFFF),
    borderWidth: 1,
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  frontStyle: const MerryGoRoundCardStyle(
    backgroundColor: Color(0xFF263238),
    borderColor: Color(0xFFFFC107),
    borderWidth: 3,
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  cardBuilder: (context, trip, index, depth) => TripCard(trip),
  detailBuilder: (context, trip, index) => TripPage(trip),
  thumbnailBuilder: (context, trip, index, selected) =>
      TripThumb(trip, selected: selected), // optional bar under the ring
);
```

- **Styling**: `style` and `frontStyle` take a `MerryGoRoundCardStyle`
  (background colour or gradient, border colour and width, radius, shadow,
  padding). Cards blend into `frontStyle` as they come to the front. Use
  `MerryGoRoundCard` on its own to style cards in a plain `MerryGoRoundCarousel`.
- **Where it opens**: `mode` takes an `ExpandableAnimationMode`: full screen
  (default), a dialog, a sheet or custom bounds. `physics`, `duration` and
  `curve` set the motion.
- **Shared elements**: wrap matching parts of the card and the page in
  `ExpandableAnimationSlot(tag: ...)` and they fly between the two.
- **From code**: give the carousel a
  `GlobalKey<MerryGoRoundCardCarouselState<T>>` and call `expand(index)` or
  `collapse()`. Inside the page, `ExpandableAnimation.of(context).collapse()`
  closes it.
- **Snapshots**: with `snapshotTransitions: true`, the card and the page are
  drawn from cached snapshots while they morph, which keeps heavy content
  smooth. The live widgets come back when the transition ends.

The expand and collapse transitions come from our
[expandable_animation](https://pub.dev/packages/expandable_animation) package,
so its widgets (`ExpandableAnimation`, `ExpandableAnimationSlot`,
`ExpandableAnimationMode`, `ExpandableAnimationPhysics`) are exported from this
package too.

## Image carousel

<img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/demo_images.gif" alt="Image carousel: the viewer rotates, zooms and swipes between photos" width="250" align="right">

`MerryGoRoundImageCarousel` puts images on the ring and opens the front one in
a full-screen viewer: pinch to zoom, pan, twist with two fingers or tap the
rotate button, double-tap to zoom, and swipe to the other images. If you close
the viewer on a different image, the ring turns to it.

```dart
MerryGoRoundImageCarousel(
  images: const [
    AssetImage('assets/beach.jpg'),
    AssetImage('assets/forest.jpg'),
    NetworkImage('https://example.com/city.jpg'),
  ],
  semanticLabels: const ['Beach', 'Forest', 'City'],
  showThumbnails: true,
  loadingBuilder: (context, index) =>
      const Center(child: CircularProgressIndicator()),
)
```

The ring decodes each image at card size (`resizeCardImages`), so a ring of
12-megapixel photos takes a few megabytes rather than about 48 MB per photo.
These small versions are loaded ahead of time; the viewer loads the full image
when it opens (and the ones on either side), showing the small version until
then. `fit`, `style`, `frontStyle`, `errorBuilder`, `viewerBackgroundColor`,
`maxScale` and `enableRotation` customise it.

## Vertical rings

<img src="https://raw.githubusercontent.com/boffincoders/merry_go_round_carousel/main/screenshots/demo_picker.gif" alt="Vertical ring: a playlist picker drum that settles on a mood with a small bounce" width="240" align="right">

Set `axis: Axis.vertical` to turn the ring round a horizontal axle: a drum
for pickers and lists. Swipe up and down, or use the up and down arrow keys.
`snapSpring` lets it settle on an item with a bounce, and
`itemDependsOnDepth: false` builds the rows once instead of on every frame.

```dart
MerryGoRoundCarousel.builder(
  axis: Axis.vertical,
  itemCount: moods.length,
  itemSize: const Size(260, 64),
  tilt: 0,
  backOpacity: 1,
  snapSpring: SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 220,
    ratio: 0.55,
  ),
  itemDependsOnDepth: false,
  onSelectedItemChanged: (i) => setState(() => selected = i),
  itemBuilder: (context, i, depth) => MoodRow(mood: moods[i]),
)
```

<br clear="right">

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `radius` | auto | Ring radius in logical pixels. When null it is sized from the item count and `itemSpacing`, and shrunk to fit narrow screens |
| `itemSpacing` | `1.6` | Space per item around the ring, in item widths (used when `radius` is null) |
| `itemSize` | `Size(110, 150)` | Size of each item before depth scaling |
| `tilt` | `0.25` | How much the ring is seen from above (0 = flat side view) |
| `backScale` / `backOpacity` | `0.55` / `0.55` | Scale and opacity of the item at the very back. `backOpacity: 1` turns fading off, which is cheaper to paint |
| `faceOutward` | `true` | Turn items in 3D to follow the ring |
| `perspective` | `0.0015` | Strength of the 3D perspective |
| `autoRotate` | `false` | Keep turning on its own |
| `autoRotateSpeed` | `0.35` | Radians per second (negative reverses) |
| `autoRotateResumeDelay` | `2s` | Pause after the user lets go |
| `enableDrag` | `true` | Allow swiping |
| `dragSensitivity` | `1.0` | Multiplier for drag, fling and (unless `scrollWheelSensitivity` is set) scroll wheel |
| `scrollBehavior` | `always` | Which mouse-wheel / trackpad scrolls rotate the carousel: `always`, `horizontalOnly`, `whenFocused` or `never`. See [Inside a scrolling page](#inside-a-scrolling-page) |
| `scrollWheelSensitivity` | `dragSensitivity` | Multiplier for scroll-wheel distance only |
| `axis` | `horizontal` | `Axis.vertical` turns the ring round a horizontal axle (a drum): swipe up and down, up and down arrow keys |
| `enableKeyboard` | `true` | Arrow keys rotate it once it has focus (left/right, or up/down for a vertical ring) |
| `snapToItem` | `true` | Settle with an item at the front |
| `snapSpring` | – | `SpringDescription` to settle on an item with, keeping the release speed (an underdamped spring bounces) |
| `friction` | `0.08` | Fraction of fling speed kept after 1 s |
| `rotateOnTap` | `true` | Tap an item to bring it forward |
| `onIndexChanged` | – | Front item changed (also fires for items that only pass the front during a spin) |
| `onSelectedItemChanged` | – | The wheel came to rest on a different item. Use this for expensive work such as loading details |
| `onItemTap` | – | Item tapped, or Enter/Space pressed while focused |
| `onDragStart` / `onDragEnd` | – | The user started / stopped dragging |
| `center` | – | Widget in the middle of the ring |
| `addRepaintBoundaries` | `true` | Wrap each item in a `RepaintBoundary` so moving it doesn't repaint its contents |
| `itemDependsOnDepth` | `true` | `.builder` only. Set to `false` when items look the same at any depth: each is built once and reused while the ring turns |
| `itemKey` | – | What identifies each item, such as its id. The front item then stays at the front when the list changes, and the change is animated. See [Lists that change](#lists-that-change) |
| `itemChangeDuration` | `400ms` | How long items take to move, fade in and fade out after a change (needs `itemKey`) |
| `visibleItemCount` | all | The most items on the ring at a time (3 or more). See [Long lists](#long-lists) |
| `semanticLabel` | – | What screen readers call the carousel, e.g. "Destinations" |
| `semanticValueBuilder` | `"3 of 8"` | Position text read by screen readers (override to translate) |
| `showFocusHighlight` | `true` | Outline the front item while the carousel has keyboard focus |
| `focusDecoration` | 3 px rounded border | Decoration for that outline. The default colour is `DefaultSelectionStyle.cursorColor` (the theme's primary colour in a `MaterialApp`) |

The controller also exposes `currentIndex`, `angle`, `isMoving` and
`isAutoRotating`. `next()`, `previous()` and `animateToIndex()` return a
`Future` that completes when the rotation finishes.

## Selection: while spinning vs. at rest

`onIndexChanged` fires every time a different item reaches the front, including
items that only pass by during a fling. That is right for a lightweight label,
but too often for a network call. `onSelectedItemChanged` fires only once the
wheel has come to rest on a different item:

```dart
MerryGoRoundCarousel.builder(
  // ...
  onIndexChanged: (i) => setState(() => title = items[i].name), // cheap, live
  onSelectedItemChanged: (i) => loadDetails(items[i].id),        // once settled
);
```

While `autoRotate` is turning the wheel it is never at rest, so
`onSelectedItemChanged` waits until rotation pauses (for example after the user
taps or swipes).

## Lists that change

Without `itemKey`, the ring only knows positions: insert an item before the
front one and a different item is at the front. Give each item an identity and
the ring follows the item instead:

```dart
MerryGoRoundCarousel.builder(
  itemCount: items.length,
  itemKey: (i) => items[i].id, // must be different for every item
  itemBuilder: (context, i, depth) => MyCard(item: items[i]),
);
```

Then call `setState` with the new list. The front item stays at the front, new
items fade in, removed ones fade out, and the rest slide to their new places.
Items keep their widget state when they move. With reduced motion the change is
instant.

The card carousel takes `itemKey: (item, index) => item.id`, and an open card
stays open when its position changes (it closes if its item is removed). The
image carousel takes a list, `imageKeys`.

## Long lists

`visibleItemCount` limits how many items are on the ring. The others are not
built; they come in at the back as the ring turns, and every item can still be
reached:

```dart
MerryGoRoundCarousel.builder(
  itemCount: 200,
  visibleItemCount: 9,
  itemBuilder: (context, i, depth) => MyCard(item: items[i]),
);
```

It works on the card and image carousels too. The image carousel then loads
card images as they come onto the ring instead of all at the start.

## Accessibility

- Screen readers see the carousel as one adjustable control with your
  `semanticLabel` and its position ("3 of 8"). Swiping up or down with
  TalkBack/VoiceOver moves to the next or previous item. Items are read in list
  order and the front item is marked as selected.
- Auto-rotation is switched off while a screen reader is running, so the
  position isn't announced over and over.
- When the system asks for reduced motion (`MediaQuery.disableAnimations`),
  auto-rotation is switched off and next/previous/tap move instantly instead of
  animating.
- Keyboard: left and right arrows rotate, Enter or Space activates the front
  item (`onItemTap`).
- While the carousel has keyboard focus, the front item gets an outline
  (`focusDecoration`), so keyboard users can see where focus is and which item
  Enter will activate. It only appears for keyboard navigation, not after a
  click or tap. Turn it off with `showFocusHighlight: false`.

## Performance

The wheel moves every item on every frame of a spin. By default the item
builder runs for every item on every frame, so items can follow their `depth`.
To keep that cheap:

- If your items don't use `depth`, pass `itemDependsOnDepth: false` to
  `MerryGoRoundCarousel.builder` (or `cardDependsOnDepth: false` to the card
  carousel): each item is built once and only moved while the ring turns. The
  image carousel does this for you.
- Keep the cards' own build methods light, and make anything that doesn't depend
  on `depth` a `const` widget or build it once outside the builder. With the
  default constructor (a `children` list) the same widget instances are reused,
  so Flutter skips rebuilding them.
- Each item is wrapped in a `RepaintBoundary` (`addRepaintBoundaries`), so
  moving it doesn't repaint its contents.
- Do expensive work in `onSelectedItemChanged`, not `onIndexChanged`.
- With more than about 12 items, set `visibleItemCount` so only that many are
  built and painted.
- If painting is the bottleneck, try `backOpacity: 1`. Items then don't fade
  towards the back, and the GPU doesn't need a separate layer for each one. With
  12 image cards on a Snapdragon 765G, painting took about a third less time
  (building took about 2 ms more). On a low-end phone it helped much less.
- For low-end Android phones, keep about 5 cards on the ring and leave out
  shadows, which the card and image carousels have by default:
  `style: MerryGoRoundImageCarousel.defaultStyle.copyWith(boxShadow: const [])`.
  On a Snapdragon 625, 5 image cards took 22 ms to paint with shadows and 12 ms
  without.
- In the image carousel, keep `resizeCardImages` on so images are decoded at
  card size.
- Profile with real cards in Flutter DevTools. On an iPhone 12 even 20 cards
  stay well within budget; on a mid-range Android phone (Snapdragon 765G), 5–8
  cards stay within a 60 Hz frame budget and from about 12 cards painting starts
  to drop frames. See the
  [benchmarks](https://boffincoders.github.io/merry_go_round_carousel/benchmarks/).

The example app includes a frame-timing benchmark
(`example/integration_test/carousel_perf_test.dart`); see the example's README
for how to run it on your own devices. It reports missed frames against both a
60 Hz budget and the display's own refresh rate (11.1 ms at 90 Hz, 8.3 ms at
120 Hz).

## Phones, tablets and web

When `radius` is null, the ring is only as big as the items need, so on a
wide screen it stays centered instead of spreading edge to edge. To make the
cards themselves bigger on larger screens, pick `itemSize` from the screen
width:

```dart
Size itemSizeFor(double width) {
  if (width >= 1024) return const Size(180, 230); // desktop
  if (width >= 600) return const Size(150, 190);  // tablet
  return const Size(110, 140);                    // phone
}

MerryGoRoundCarousel.builder(
  itemSize: itemSizeFor(MediaQuery.sizeOf(context).width),
  // ...
);
```

Use `itemSpacing` (or a fixed `radius`) to make the ring wider or tighter.

### Inside a scrolling page

By default any mouse-wheel or trackpad scroll over the carousel turns it, which
also means the page can't be scrolled while the pointer is over it. Inside a
vertically scrolling page, use `horizontalOnly`: the wheel scrolls the page as
usual, and sideways trackpad swipes or Shift + wheel turn the carousel.

```dart
MerryGoRoundCarousel.builder(
  scrollBehavior: MerryGoRoundScrollBehavior.horizontalOnly,
  // ...
);
```

| `scrollBehavior` | Turns the carousel | Goes to the page |
|---|---|---|
| `always` (default) | every scroll | nothing |
| `horizontalOnly` | horizontal scrolls, Shift + wheel | vertical scrolls |
| `whenFocused` | every scroll, once the carousel is clicked, tapped or tabbed to | every scroll until then |
| `never` | nothing | every scroll |

Dragging with a mouse or finger works the same in every mode.

## Example

The example app has two pages:

- **Basic**: a fixed list of items with auto-rotate, next/previous buttons and a
  center pole.
- **Card carousel**: styled trip cards with a thumbnail bar; the front card
  expands into a detail page with a shared icon, and snapshot transitions can
  be switched on.
- **Image carousel**: a photo ring with the full-screen viewer.
- **From server**: options loaded from a mock REST API (`example/lib/mock_api.dart`),
  with loading, error and retry states. It shows every field of the selected
  option, and `itemKey` keeps the same option at the front after a refresh or
  when the price filter changes the list. Swap
  `MockApi.fetchDestinations` for a real `http` call to use your own backend.

The carousel only deals in indexes, so the selected option is `items[index]`:

```dart
MerryGoRoundCarousel.builder(
  controller: controller,
  itemCount: items.length,
  onSelectedItemChanged: (i) => setState(() => selected = items[i]),
  onItemTap: (i) => openDetails(items[i]),
  itemBuilder: (context, i, depth) => MyCard(item: items[i]),
);

// Or at any time:
final current = items[controller.currentIndex];
```

To run it:

```
cd example
flutter run                                   # Android and iOS folders are included
flutter create --org com.boffincoders .       # only for web, macOS, Windows or Linux
```

## FAQ

### Is this a flat image slider?

No. Photos can sit on the ring and open in a viewer
(`MerryGoRoundImageCarousel`), but the layout is a 3D circle, not a row.
See the [rotating image gallery](https://boffincoders.github.io/merry_go_round_carousel/examples/image-gallery/).

### How many items should I put on the ring?

About 5 to 12 at a time. For a longer list, set `visibleItemCount` and the rest
come in at the back. Every item on the ring is painted while it turns. On a mid-range
Android phone, painting starts to drop frames from about 12 cards. See the
[benchmarks](https://boffincoders.github.io/merry_go_round_carousel/benchmarks/).

### How do I build a 3D carousel?

Pass a list of widgets to `MerryGoRoundCarousel`, or use `.builder` when the
front card should reflect `depth`. See
[Getting started](#quick-start) and
[Build a 3D carousel](https://boffincoders.github.io/merry_go_round_carousel/examples/3d-carousel/).

### How do I make a vertical wheel?

Set `axis: Axis.vertical`. Swipes and the up and down arrow keys turn it.
See the [vertical carousel guide](https://boffincoders.github.io/merry_go_round_carousel/examples/vertical-carousel/).

### Does auto-rotate keep going for screen readers and reduced motion?

No. Auto-rotation switches off while a screen reader is running, and when the
platform asks for reduced motion (`MediaQuery.disableAnimations`). In that
reduced-motion mode, next, previous and tap move instantly. A drag also pauses
auto-rotation, and a card carousel pauses it while a card is open.

### How is this different from CarouselView, PageView and carousel_slider?

Those are linear. This package shows every item at once on a circular ring
with perspective. See the
[comparison](https://boffincoders.github.io/merry_go_round_carousel/compare/).

### Which Flutter version does it need?

Flutter 3.27 and Dart 3.6 or later. The only dependency is
[expandable_animation](https://pub.dev/packages/expandable_animation), which
draws the card and image expansions. It runs on Android, iOS, web and desktop.

More answers are on the [website FAQ](https://boffincoders.github.io/merry_go_round_carousel/faq/).

## Support the package

If this carousel is useful to you, please [give it a like on pub.dev](https://pub.dev/packages/merry_go_round_carousel) and
a ⭐ on [GitHub](https://github.com/boffincoders/merry_go_round_carousel). It helps other developers find it. Bug reports and
feature ideas are welcome in the [issue tracker](https://github.com/boffincoders/merry_go_round_carousel/issues).

## License

MIT, see [LICENSE](LICENSE).

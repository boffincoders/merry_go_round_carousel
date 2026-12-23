## 0.7.0

**New**
- `itemKey`: tell the carousel what identifies each item, such as its id. When items are added, removed or reordered, the item at the front stays at the front, new items fade in, removed ones fade out and the rest slide to their new places. Items keep their widget state when they move. Without `itemKey` the carousel works as before. Available on `MerryGoRoundCarousel` and `MerryGoRoundCardCarousel`; `MerryGoRoundImageCarousel` takes a list, `imageKeys`.
- `itemChangeDuration`: how long that animation takes (400 ms by default). It is instant when the system asks for reduced motion.
- `visibleItemCount`: the most items on the ring at a time, for long lists. The others are not built and come in at the back as the ring turns. Available on all three carousels. The thumbnail bar then builds only the thumbnails in view, and the image carousel loads card images as they come onto the ring.
- With keys, an open card stays open when its position in the list changes, and closes if its item is removed. The image viewer stays on the same image when images are added or removed.
- `backOpacity` on `MerryGoRoundCardCarousel` and `MerryGoRoundImageCarousel`. Set it to 1 to turn fading off: with 12 image cards on a mid-range Android phone, painting took about a third less time ([measurements](https://boffincoders.github.io/merry_go_round_carousel/benchmarks/#fading)).

**Fixes**
- Auto-rotation no longer stops for good when the list changes right after a mouse-wheel scroll.

**Requirements**
- Depends on [expandable_animation](https://pub.dev/packages/expandable_animation) `^0.7.0` (was `^0.6.1`).

## 0.6.1

**Docs**
- README: a banner, more badges (coverage, downloads, platforms, WebAssembly), an FAQ, and a comparison with `CarouselView`, `PageView` and `carousel_slider`.
- Website: a [guide for each kind of carousel](https://boffincoders.github.io/merry_go_round_carousel/examples/), an [FAQ](https://boffincoders.github.io/merry_go_round_carousel/faq/) and a [comparison page](https://boffincoders.github.io/merry_go_round_carousel/compare/).
- Clearer package description for pub.dev search.

No code changes.

## 0.6.0

**New**
- `axis: Axis.vertical`: a ring that turns round a horizontal axle, like a drum or a picker. Swipe up and down, or use the up and down arrow keys. Available on `MerryGoRoundCarousel`, `MerryGoRoundCardCarousel` and `MerryGoRoundImageCarousel`.
- `snapSpring`: settle on an item with a spring that keeps the speed the wheel was released with. An underdamped spring overshoots and bounces back.
- `itemDependsOnDepth: false` on `MerryGoRoundCarousel.builder` (and `cardDependsOnDepth: false` on the card carousel): items that look the same at any depth are built once and reused while the ring turns, instead of being rebuilt on every frame. They are rebuilt when the carousel is, or when an inherited widget they use (such as the theme) changes.
- `focusDecoration` on `MerryGoRoundCardCarousel` and `MerryGoRoundImageCarousel`.
- `MerryGoRoundImageCarousel.resizeCardImages` (on by default): the ring decodes images at card size, and only those small versions are loaded ahead of time. The viewer loads the full image when it opens, and the images on either side of it, and shows the card's version until it has loaded. This uses far less memory with large photos.

**Fixes**
- The keyboard focus outline on the card and image carousels now has the front card's corners. It used fixed 8 px corners, which cut across the corners of cards with larger radii and let the card's background show through.

**Performance**
- The image carousel builds its cards once instead of on every frame.
- Rounded card corners are clipped without updating the accessibility tree, which saves work on every frame while cards blend into `frontStyle`.

**Breaking**
- Removed `enableScrollWheel`, deprecated since 0.2.0. Use `scrollBehavior: MerryGoRoundScrollBehavior.never` instead of `enableScrollWheel: false`.

**Requirements**
- Depends on [expandable_animation](https://pub.dev/packages/expandable_animation) `^0.6.1` (was `^0.4.1`), which brings its fixes for interrupted and dragged transitions and a zoom animation leak.

**Tests and tools**
- Golden tests for the ring, a vertical ring, card styles and an expanded card (tagged `golden`, generated on macOS).
- Gesture tests for vertical rings, spring snapping, and a ring inside a vertically scrolling page.
- The frame-timing benchmark reports missed frames against the display's refresh rate (90 Hz and 120 Hz screens), and measures cached items.
- New "Vertical picker" example: a playlist picker on a vertical drum.

## 0.5.0

**New**
- `MerryGoRoundCardCarousel`: a ready-made card carousel. Items are drawn as styled cards, and the front card expands into a full-screen detail view (tap it, swipe it up, or press Enter). Drag the view down, press back or Escape, or call `collapse()` to put it back on the ring. Includes a thumbnail bar (`thumbnailBuilder`), shared elements (`ExpandableAnimationSlot`), springs (`physics`), dialogs, sheets and custom bounds (`mode`), and `expand()`/`collapse()` from code through `MerryGoRoundCardCarouselState`. Auto-rotation moves forwards through the items (like `next()`) and stops while a card is open.
- `MerryGoRoundCardStyle` and `MerryGoRoundCard`: background colour or gradient, border colour and width, corner radius, shadow and padding. Use `frontStyle` for a different look at the front; cards blend between the two. The border is drawn over the content, so a changing border width never moves the content.
- `MerryGoRoundImageCarousel`: a ring of images with a full-screen viewer: pinch to zoom, pan, two-finger rotation and a rotate button, double-tap zoom, and swiping between images. Closing the viewer on another image turns the ring to it. Images are precached; `loadingBuilder` and `errorBuilder` customise loading and errors.
- `snapshotTransitions`: draws the card and the expanded view from snapshots while they morph, to keep transitions smooth with heavy content.
- `ExpandableAnimation`, `ExpandableAnimationSlot`, `ExpandableAnimationMode`, `ExpandableAnimationPhysics` and `ExpandableAnimationGestureConfig` are exported from this package.

**Fixes**
- A stateful item lost its state (and was rebuilt from scratch) each time it reached the exact front of the ring or gained the keyboard focus outline, because a wrapper widget was added and removed. Items now keep the same widget tree wherever they are on the ring.

**Requirements**
- Now depends on [expandable_animation](https://pub.dev/packages/expandable_animation) `^0.4.1`, which provides the expand and collapse transitions (0.4.1 lets diagonal pinches zoom in the image viewer).
- Minimum Flutter 3.27 and Dart 3.6 (was Flutter 3.10 and Dart 3.0).

**Example and docs**
- New "Card carousel" and "Image carousel" pages in the example app and the live demo.
- The example app's id is now `com.boffincoders.merryGoRoundCarouselExample` on Android and iOS, and its `android/` and `ios/` folders are in the repository.
- Frame-timing benchmark results from a real Android phone (Snapdragon 765G) on the website. The benchmark no longer needs a connection to the Dart VM service, which physical Android devices refuse.
- Website with documentation, examples, benchmarks and a roadmap: https://boffincoders.github.io/merry_go_round_carousel/ (the live demo moved to `/demo/`).

## 0.4.1

**Docs**
- Live demo: the example app runs in the browser at https://boffincoders.github.io/merry_go_round_carousel/ (also the package homepage).
- README: pub badges, a quick-start snippet, a comparison with flat sliders and a "support the package" section.
- Clearer package description and topics so the package is easier to find on pub.dev.

No code changes.

## 0.4.0

**Fixes**
- A `next()`, `previous()`, `animateToIndex()`, arrow-key step or tap-to-front started within 150 ms of a mouse-wheel or trackpad scroll was undone: when the scroll finished, the wheel snapped back to the nearest item and replaced the new animation. Navigation started after a scroll now always wins.

## 0.3.0

**New**
- `scrollBehavior` (`MerryGoRoundScrollBehavior`): choose which mouse-wheel and trackpad scrolls turn the carousel: `always` (default, as before), `horizontalOnly`, `whenFocused` or `never`. Scrolls the carousel doesn't handle now reach an enclosing scroll view, so with `horizontalOnly` a page with a carousel on it scrolls normally under the mouse wheel. Shift + wheel counts as horizontal on every desktop platform.
- `scrollWheelSensitivity`: tune scroll-wheel speed separately from `dragSensitivity` (which it falls back to).
- Keyboard focus outline: while the carousel has keyboard focus, the front item is outlined, so keyboard users can see where focus is and which item Enter/Space activates. It is only drawn for keyboard navigation, not after a click or tap. Customise it with `focusDecoration`, or turn it off with `showFocusHighlight: false`.

**Deprecated**
- `enableScrollWheel`. Use `scrollBehavior: MerryGoRoundScrollBehavior.never` instead of `enableScrollWheel: false`. It still works in 0.3.0 and will be removed in a later release. Setting both is an error.

**Example**
- The "From server" page uses `horizontalOnly`, so the mouse wheel scrolls its details section.
- The "From server" page can now be opened from the app bar (it wasn't reachable before).
- Frame-timing benchmarks: `integration_test/carousel_perf_test.dart` and `test_driver/perf_driver.dart`. See the example's README.

## 0.2.0

**New**
- `onSelectedItemChanged`: called when the wheel comes to rest on a different item. Unlike `onIndexChanged`, it doesn't fire for items that only pass the front during a spin.
- `onDragStart` / `onDragEnd` callbacks.
- `MerryGoRoundController.isMoving` and `isAutoRotating`.
- Accessibility: the carousel is an adjustable control for screen readers (`semanticLabel`, `semanticValueBuilder`, swipe up/down to rotate). Items are read in list order with the front item marked selected. Enter/Space activates the front item.
- Respects reduced motion (`MediaQuery.disableAnimations`): no auto-rotation, and steps move instantly.
- `addRepaintBoundaries` (default `true`) wraps each item in a `RepaintBoundary`.

**Fixes**
- Disposing the carousel during an animation no longer leaves a pending timer behind.
- A drag, scroll-wheel turn, jump or item-count change now always cancels the running animation and any queued next/previous steps.
- After an animation was replaced by another, auto-rotation could resume immediately instead of after `autoRotateResumeDelay`.
- When the list shrinks past the front item, `onIndexChanged` and controller listeners are now told about the new front item.
- `next()` / `previous()` with fewer than two items no longer spin a full circle.
- Programmatic rotation is ignored while the user is dragging.
- Auto-rotation is paused while a screen reader is running.

**Other**
- Both constructors now validate their arguments the same way (radius, spacing, sensitivity, perspective, friction, initial index; item size is checked at build time).
- Many new tests covering lifecycle and interaction edge cases.
- Source split into smaller files (widget, state, input, layout, controller, types). No API change.

## 0.1.0

- First release: `MerryGoRoundCarousel`, `MerryGoRoundCarousel.builder` and `MerryGoRoundController`.
- Ring sizes itself from the item count (`itemSpacing`) instead of filling the full width, so it looks right on tablets and web.
- Mouse wheel / trackpad scrolling, arrow-key navigation and mouse cursors for web and desktop.

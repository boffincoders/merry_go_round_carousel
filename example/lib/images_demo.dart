import 'package:flutter/material.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

/// A photo ring: tap the front photo to open the viewer, then pinch, pan,
/// rotate, double-tap or swipe to the next photo.
class ImagesDemoPage extends StatelessWidget {
  const ImagesDemoPage({super.key});

  // Fixed photos from picsum.photos (which allows cross-origin loading, so
  // they also work in the web demo).
  static const _photos = [
    (id: 1015, label: 'River in a valley'),
    (id: 1018, label: 'Mountains under clouds'),
    (id: 1039, label: 'Waterfall in a forest'),
    (id: 1043, label: 'Coastline at sunset'),
    (id: 1050, label: 'Snowy peaks'),
    (id: 1067, label: 'City skyline'),
    (id: 1074, label: 'Lion resting'),
    (id: 110, label: 'Country road'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Scaffold(
      appBar: AppBar(title: const Text('Image carousel')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tap the front photo to open the viewer',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              MerryGoRoundImageCarousel(
                images: [
                  for (final p in _photos)
                    NetworkImage('https://picsum.photos/id/${p.id}/900/1200'),
                ],
                semanticLabels: [for (final p in _photos) p.label],
                semanticLabel: 'Photos',
                itemSize: wide ? const Size(170, 230) : const Size(130, 175),
                tilt: 0.28,
                autoRotate: true,
                autoRotateSpeed: 0.25,
                showThumbnails: true,
                frontStyle: const MerryGoRoundCardStyle(
                  backgroundColor: Color(0xFF202020),
                  borderColor: Colors.white,
                  borderWidth: 3,
                  boxShadow: [
                    BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 20,
                        offset: Offset(0, 8)),
                  ],
                ),
                loadingBuilder: (context, index) => const Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorBuilder: (context, index, error) => const Center(
                  child: Icon(Icons.broken_image, color: Colors.white54),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'In the viewer: pinch to zoom, twist with two fingers or tap '
                'rotate, double-tap to zoom, swipe to the next photo, and '
                'drag down to close.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

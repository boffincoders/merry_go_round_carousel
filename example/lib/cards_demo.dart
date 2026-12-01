import 'package:flutter/material.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

/// A trip planner: styled cards on the ring, a thumbnail bar, and the front
/// card expands into a full-screen detail page.
class CardsDemoPage extends StatefulWidget {
  const CardsDemoPage({super.key});

  @override
  State<CardsDemoPage> createState() => _CardsDemoPageState();
}

class _Trip {
  const _Trip(this.name, this.country, this.icon, this.color, this.blurb);
  final String name;
  final String country;
  final IconData icon;
  final Color color;
  final String blurb;
}

const _trips = [
  _Trip('Kyoto', 'Japan', Icons.temple_buddhist, Color(0xFFD84315),
      'Temples, tea houses and maple-lined streets in the old capital.'),
  _Trip('Reykjavik', 'Iceland', Icons.ac_unit, Color(0xFF0277BD),
      'Northern lights, hot springs and black-sand beaches.'),
  _Trip('Marrakesh', 'Morocco', Icons.mosque, Color(0xFFEF6C00),
      'Spice markets, riads and the Atlas mountains on the horizon.'),
  _Trip('Queenstown', 'New Zealand', Icons.landscape, Color(0xFF2E7D32),
      'Lakes, alpine trails and the adventure capital of the world.'),
  _Trip('Lisbon', 'Portugal', Icons.tram, Color(0xFF6A1B9A),
      'Yellow trams, tiled facades and pastéis de nata.'),
  _Trip('Cusco', 'Peru', Icons.terrain, Color(0xFF4E342E),
      'Inca stonework and the gateway to Machu Picchu.'),
  _Trip('Havana', 'Cuba', Icons.directions_car, Color(0xFF00838F),
      'Classic cars, salsa and colourful colonial streets.'),
];

class _CardsDemoPageState extends State<CardsDemoPage> {
  final _controller = MerryGoRoundController();
  bool _snapshots = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Scaffold(
      appBar: AppBar(title: const Text('Card carousel')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tap or swipe up the front card to open it',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              MerryGoRoundCardCarousel<_Trip>(
                controller: _controller,
                items: _trips,
                itemSize: wide ? const Size(170, 230) : const Size(130, 175),
                tilt: 0.28,
                autoRotate: true,
                autoRotateSpeed: 0.25,
                semanticLabel: 'Trips',
                snapshotTransitions: _snapshots,
                physics: const ExpandableAnimationPhysics.spring(
                  dampingRatio: 0.85,
                ),
                style: MerryGoRoundCardStyle(
                  backgroundColor: scheme.surfaceContainerHighest,
                  borderColor: scheme.outlineVariant,
                  borderWidth: 1,
                  borderRadius: const BorderRadius.all(Radius.circular(22)),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 10,
                        offset: Offset(0, 4)),
                  ],
                ),
                frontStyle: MerryGoRoundCardStyle(
                  backgroundColor: scheme.surfaceContainerHighest,
                  borderColor: scheme.primary,
                  borderWidth: 3,
                  borderRadius: const BorderRadius.all(Radius.circular(22)),
                  boxShadow: [
                    BoxShadow(
                        color: scheme.primary.withAlpha(90),
                        blurRadius: 22,
                        offset: const Offset(0, 8)),
                  ],
                ),
                expandedColor: scheme.surface,
                cardBuilder: (context, trip, index, depth) =>
                    _TripCard(trip: trip),
                detailBuilder: (context, trip, index) =>
                    _TripDetails(trip: trip),
                thumbnailBuilder: (context, trip, index, selected) =>
                    AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: trip.color.withAlpha(selected ? 255 : 120),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Icon(trip.icon, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Previous',
                    onPressed: () => _controller.previous(),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  const SizedBox(width: 16),
                  FilterChip(
                    label: const Text('Snapshot transitions'),
                    selected: _snapshots,
                    onSelected: (v) => setState(() => _snapshots = v),
                  ),
                  const SizedBox(width: 16),
                  IconButton.filledTonal(
                    tooltip: 'Next',
                    onPressed: () => _controller.next(),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});
  final _Trip trip;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            width: double.infinity,
            color: trip.color,
            child: ExpandableAnimationSlot(
              tag: 'icon',
              fit: BoxFit.contain,
              child: Icon(trip.icon, color: Colors.white, size: 48),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(trip.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(trip.country, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TripDetails extends StatelessWidget {
  const _TripDetails({required this.trip});
  final _Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 280,
              color: trip.color,
              child: SafeArea(
                child: Stack(
                  children: [
                    Center(
                      child: ExpandableAnimationSlot(
                        tag: 'icon',
                        fit: BoxFit.contain,
                        child: Icon(trip.icon, color: Colors.white, size: 120),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        tooltip: 'Close',
                        color: Colors.white,
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            ExpandableAnimation.of(context).collapse(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList.list(
              children: [
                Text(trip.name, style: text.headlineMedium),
                Text(trip.country, style: text.titleMedium),
                const SizedBox(height: 16),
                Text(trip.blurb, style: text.bodyLarge),
                const SizedBox(height: 24),
                Text(
                  'Drag this page down, press back or tap close to put the '
                  'card back on the ring.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => ScaffoldMessenger.maybeOf(context)
                      ?.showSnackBar(
                          SnackBar(content: Text('Booked ${trip.name}'))),
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Book this trip'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

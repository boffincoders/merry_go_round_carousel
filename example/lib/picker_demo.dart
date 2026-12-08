import 'package:flutter/material.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

/// A playlist picker: a vertical drum that settles on a mood with a small
/// bounce. The rows look the same wherever they are on the drum, so they are
/// built once (`itemDependsOnDepth: false`) and only moved while it turns.
class PickerDemoPage extends StatefulWidget {
  const PickerDemoPage({super.key});

  @override
  State<PickerDemoPage> createState() => _PickerDemoPageState();
}

class _Mood {
  const _Mood(this.name, this.tracks, this.icon, this.color);
  final String name;
  final int tracks;
  final IconData icon;
  final Color color;
}

const _moods = [
  _Mood('Focus', 42, Icons.center_focus_strong, Color(0xFF3949AB)),
  _Mood('Workout', 35, Icons.fitness_center, Color(0xFFD81B60)),
  _Mood('Chill', 58, Icons.waves, Color(0xFF00897B)),
  _Mood('Road trip', 64, Icons.directions_car, Color(0xFFF4511E)),
  _Mood('Sleep', 27, Icons.bedtime, Color(0xFF5E35B1)),
  _Mood('Party', 49, Icons.celebration, Color(0xFFFFB300)),
  _Mood('Cooking', 31, Icons.restaurant, Color(0xFF6D4C41)),
  _Mood('Rainy day', 38, Icons.umbrella, Color(0xFF546E7A)),
];

class _PickerDemoPageState extends State<PickerDemoPage> {
  final _controller = MerryGoRoundController();
  int _selected = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mood = _moods[_selected];
    return Scaffold(
      appBar: AppBar(title: const Text('Playlist picker')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Swipe up or down to pick a mood', style: text.bodyMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 420,
                child: MerryGoRoundCarousel.builder(
                  controller: _controller,
                  axis: Axis.vertical,
                  itemCount: _moods.length,
                  itemSize: const Size(260, 64),
                  itemSpacing: 1.5,
                  tilt: 0,
                  // Opaque rows, so the rows at the back of the drum don't
                  // show through the ones in front.
                  backOpacity: 1,
                  backScale: 0.8,
                  semanticLabel: 'Moods',
                  snapSpring: SpringDescription.withDampingRatio(
                    mass: 1,
                    stiffness: 220,
                    ratio: 0.55,
                  ),
                  itemDependsOnDepth: false,
                  onSelectedItemChanged: (i) => setState(() => _selected = i),
                  itemBuilder: (context, index, depth) =>
                      _MoodRow(mood: _moods[index]),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: FilledButton.icon(
                  key: ValueKey(mood.name),
                  style: FilledButton.styleFrom(backgroundColor: mood.color),
                  onPressed: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                        SnackBar(content: Text('Playing ${mood.name}'))),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('Play ${mood.name} · ${mood.tracks} tracks'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  const _MoodRow({required this.mood});
  final _Mood mood;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mood.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(mood.icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mood.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
            ),
            Text('${mood.tracks}',
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

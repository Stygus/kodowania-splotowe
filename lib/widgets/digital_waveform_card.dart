import 'package:flutter/material.dart';

import 'waveform_painter.dart';

/// Karta z etykietą i wykresem przebiegu cyfrowego.
class DigitalWaveformCard extends StatelessWidget {
  const DigitalWaveformCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.bits,
    required this.color,
    this.errorIndices = const {},
    this.trailing,
    this.minHeight = 88,
  });

  final String title;
  final String subtitle;
  final List<int> bits;
  final Color color;
  final Set<int> errorIndices;
  final Widget? trailing;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: minHeight,
              width: double.infinity,
              child: bits.isEmpty
                  ? Center(
                      child: Text(
                        'Brak danych — uruchom symulację',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                  : CustomPaint(
                      painter: WaveformPainter(
                        bits: bits,
                        waveColor: color,
                        errorIndices: errorIndices,
                      ),
                      child: const SizedBox.expand(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
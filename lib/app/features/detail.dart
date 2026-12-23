import 'package:material_ui/material_ui.dart';

import '../../data/trip.dart';
import '../theme/theme.dart';
import '../widgets/trip_card.dart';

class TripView extends StatelessWidget {
  const TripView(this.trip, {this.action, super.key});
  final Trip trip;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final t = trip;
    return PageWidth(
      ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(vehicle(t), color: mint),
                    const SizedBox(width: 10),
                    Text(
                      'РЕЙС  № ${t.id.toString().padLeft(3, "0")}',
                      style: const TextStyle(color: mint, letterSpacing: 1.5),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  t.route,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  t.rate,
                  style: const TextStyle(
                    color: mint,
                    fontWeight: FontWeight.w700,
                    fontSize: 28,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final pair in [
                    ('Груз', t.cargo),
                    ('Вес', t.weight),
                    ('Кузов', t.body),
                    ('Расстояние', '${t.km} км'),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Expanded(child: Text(pair.$1)),
                          Expanded(
                            child: Text(
                              pair.$2,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 30),
                  const Text(
                    'Условия перевозки',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(t.note, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ?action,
        ],
      ),
    );
  }
}

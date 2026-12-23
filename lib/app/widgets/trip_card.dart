import 'package:material_ui/material_ui.dart';

import '../../data/trip.dart';
import '../theme/theme.dart';

IconData vehicle(Trip t) => switch (t.body) {
  'Рефрижератор' => Icons.ac_unit_rounded,
  'Бортовой' => Icons.construction_rounded,
  'Тент' => Icons.inventory_2_outlined,
  _ => Icons.local_shipping_outlined,
};

class TripCard extends StatelessWidget {
  const TripCard(this.trip, {this.open, super.key});
  final Trip trip;
  final VoidCallback? open;
  @override
  Widget build(BuildContext context) {
    final t = trip;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: mint,
                    foregroundColor: green,
                    child: Icon(vehicle(t), size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.route,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: navy,
                      ),
                    ),
                  ),
                  if (open != null)
                    const Icon(Icons.chevron_right, color: green),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${t.cargo} • ${t.weight}',
                style: const TextStyle(fontSize: 15, color: navy),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${t.body} • ${t.km} км',
                      style: const TextStyle(color: Color(0xff50646a)),
                    ),
                  ),
                  Text(
                    t.rate,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: green,
                    ),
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

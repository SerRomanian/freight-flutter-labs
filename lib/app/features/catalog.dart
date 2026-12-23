import 'package:material_ui/material_ui.dart';

import '../../data/trip.dart';
import '../theme/theme.dart';
import '../widgets/trip_card.dart';

class Catalog extends StatefulWidget {
  const Catalog(this.items, {this.open, super.key});
  final List<Trip> items;
  final ValueChanged<int>? open;
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final items = widget.items
        .where(
          (t) =>
              '${t.route} ${t.cargo} ${t.body}'.toLowerCase().contains(query),
        )
        .toList();
    return PageWidth(
      ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
        children: [
          TextField(
            onChanged: (value) =>
                setState(() => query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Город или груз',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Доступные рейсы  ·  ${items.length}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: navy,
              ),
            ),
          ),
          if (items.isEmpty) const Text('Ничего не найдено. Измените запрос.'),
          for (final t in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TripCard(
                t,
                open: widget.open == null ? null : () => widget.open!(t.id),
              ),
            ),
        ],
      ),
    );
  }
}

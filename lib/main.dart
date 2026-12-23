import 'app/features/detail.dart';

import 'package:material_ui/material_ui.dart';

import 'data/sample.dart';
import 'app/theme/theme.dart';
import 'app/features/catalog.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      appBar: AppBar(title: const Text('Грузовые рейсы')),
      body: Builder(
        builder: (context) => Catalog(
          trips,
          open: (id) => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text("О рейсе")),
                body: TripView(trips.firstWhere((t) => t.id == id)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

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
      body: const Catalog(trips),
    ),
  );
}

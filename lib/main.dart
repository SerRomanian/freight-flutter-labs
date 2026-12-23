import 'package:material_ui/material_ui.dart';

import 'app/router/router.dart';
import 'di/di.dart';
import 'data/repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setup(offline: const bool.fromEnvironment('OFFLINE'));
  runApp(MainApp(getIt<TripsRepository>()));
}

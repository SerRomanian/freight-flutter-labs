import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/catalog.dart';
import '../features/detail.dart';
import '../features/requests.dart';
import '../theme/theme.dart';
import '../../data/trip.dart';

import '../../data/repository.dart';

class MainApp extends StatefulWidget {
  const MainApp(this.repo, {super.key});
  final TripsRepository repo;
  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: const Text('Грузовые рейсы')),
          body: RequestView<List<Trip>>(
            () => HomeBloc(widget.repo),
            (data) => Catalog(data, open: (id) => context.push('/trip/$id')),
          ),
        ),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id']!);
          return Scaffold(
            appBar: AppBar(title: const Text('О рейсе')),
            body: id == null || id < 1
                ? const Center(child: Text('Некорректный номер рейса'))
                : RequestView<Trip>(
                    () => DetailBloc(widget.repo, id),
                    (trip) => TripView(trip),
                    key: ValueKey(id),
                  ),
          );
        },
      ),
    ],
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Грузовые рейсы',
    debugShowCheckedModeBanner: false,
    theme: theme,
    routerConfig: router,
  );
}

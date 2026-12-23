import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/favorites.dart';
import '../features/favorites.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/catalog.dart';
import '../features/detail.dart';
import '../features/requests.dart';
import '../features/auth_screen.dart';
import '../theme/theme.dart';
import '../../data/trip.dart';
import '../../data/accounts.dart';
import '../../data/repository.dart';

class MainApp extends StatefulWidget {
  const MainApp(this.repo, this.accounts, this.store, {super.key});
  final TripsRepository repo;
  final Accounts accounts;
  final Favorites store;
  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final router = GoRouter(
    redirect: (_, state) {
      final form =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      if (widget.accounts.uid == null) return form ? null : '/login';
      return form ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => AuthScreen(widget.accounts, register: false),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => AuthScreen(widget.accounts, register: true),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final uid = widget.accounts.uid;
          if (uid == null) {
            return const SizedBox.shrink();
          }
          return BlocProvider(
            key: ValueKey(uid),
            lazy: false,
            create: (_) =>
                FavoritesBloc(widget.store, uid)..add(ReadFavorites()),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/favorites',
            builder: (_, _) => FavoritesScreen(widget.repo),
          ),
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              appBar: AppBar(
                title: const Text('Грузовые рейсы'),
                actions: [
                  IconButton(
                    tooltip: "Избранное",
                    icon: const Icon(Icons.bookmarks_outlined),
                    onPressed: () => context.push("/favorites"),
                  ),
                  ExitButton(widget.accounts),
                ],
              ),
              body: RequestView<List<Trip>>(
                () => HomeBloc(widget.repo),
                (data) =>
                    Catalog(data, open: (id) => context.push('/trip/$id')),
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
                        (trip) =>
                            TripView(trip, action: FavoriteButton(trip.id)),
                        key: ValueKey(id),
                      ),
              );
            },
          ),
        ],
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

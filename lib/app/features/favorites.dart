import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/favorites.dart';
import '../../data/trip.dart';
import '../../data/repository.dart';
import '../theme/theme.dart';
import '../widgets/trip_card.dart';
import 'requests.dart';

sealed class FavoriteEvent {}

class ReadFavorites extends FavoriteEvent {}

class Toggle extends FavoriteEvent {
  final int id;
  Toggle(this.id);
}

class Saved {
  final Set<int> ids;
  final bool busy, error;
  const Saved(this.ids, {this.busy = false, this.error = false});
}

class FavoritesBloc extends Bloc<FavoriteEvent, Saved> {
  FavoritesBloc(Favorites store, String uid) : super(const Saved({})) {
    on<FavoriteEvent>((event, emit) async {
      if (state.busy) {
        return;
      }
      final ids = {...state.ids};
      emit(Saved(Set.unmodifiable(ids), busy: true));
      try {
        if (event is Toggle) {
          if (ids.contains(event.id)) {
            await store.remove(uid, event.id);
            ids.remove(event.id);
          } else {
            await store.save(uid, event.id);
            ids.add(event.id);
          }
          emit(Saved(Set.unmodifiable(ids)));
        } else {
          emit(Saved(await store.list(uid)));
        }
      } catch (_) {
        emit(Saved(ids, error: true));
      }
    });
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) => BlocBuilder<FavoritesBloc, Saved>(
    builder: (context, state) {
      final active = state.ids.contains(id);
      return FilledButton.icon(
        onPressed: state.busy
            ? null
            : () => context.read<FavoritesBloc>().add(
                state.error ? ReadFavorites() : Toggle(id),
              ),
        icon: Icon(
          state.error
              ? Icons.refresh
              : active
              ? Icons.bookmark
              : Icons.bookmark_border,
        ),
        label: Text(
          state.error
              ? 'Ошибка. Обновить список'
              : active
              ? 'Убрать из избранного'
              : 'В избранное',
        ),
      );
    },
  );
}

class FavoritesScreen extends StatelessWidget {
  final TripsRepository repo;
  const FavoritesScreen(this.repo, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Избранное')),
    body: BlocBuilder<FavoritesBloc, Saved>(
      builder: (context, state) {
        if (state.error) {
          return Center(
            child: FilledButton(
              onPressed: () =>
                  context.read<FavoritesBloc>().add(ReadFavorites()),
              child: const Text('Ошибка чтения. Повторить'),
            ),
          );
        }
        if (state.busy && state.ids.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.ids.isEmpty) {
          return const Center(child: Text('В избранном пока нет рейсов'));
        }
        return RequestView<List<Trip>>(
          () => HomeBloc(repo),
          (items) => PageWidth(
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final t in items.where((t) => state.ids.contains(t.id)))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TripCard(
                      t,
                      open: () => context.push('/trip/${t.id}'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/trip.dart';
import '../../data/repository.dart';

class Load extends Equatable {
  const Load();
  @override
  List<Object> get props => [];
}

sealed class Result<T> extends Equatable {
  const Result();
  @override
  List<Object?> get props => [];
}

class Loading<T> extends Result<T> {}

class Ready<T> extends Result<T> {
  const Ready(this.data);
  final T data;
  @override
  List<Object?> get props => [data];
}

class Failure<T> extends Result<T> {}

abstract class RequestBloc<T> extends Bloc<Load, Result<T>> {
  RequestBloc(Future<T> Function() fetch) : super(Loading<T>()) {
    on<Load>((event, emit) async {
      emit(Loading<T>());
      try {
        emit(Ready(await fetch()));
      } catch (e, s) {
        addError(e, s);
        emit(Failure<T>());
      }
    });
  }
}

class HomeBloc extends RequestBloc<List<Trip>> {
  HomeBloc(TripsRepository repository) : super(repository.all);
}

class RequestView<T> extends StatelessWidget {
  const RequestView(this.create, this.success, {super.key});
  final RequestBloc<T> Function() create;
  final Widget Function(T data) success;
  @override
  Widget build(BuildContext context) => BlocProvider<RequestBloc<T>>(
    create: (_) => create()..add(const Load()),
    child: BlocBuilder<RequestBloc<T>, Result<T>>(
      builder: (context, state) => switch (state) {
        Loading<T>() => const Center(child: CircularProgressIndicator()),
        Ready<T>(:final data) => success(data),
        Failure<T>() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Не удалось загрузить данные'),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () =>
                    context.read<RequestBloc<T>>().add(const Load()),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      },
    ),
  );
}

class DetailBloc extends RequestBloc<Trip> {
  DetailBloc(TripsRepository repository, int id)
    : super(() => repository.byId(id));
}

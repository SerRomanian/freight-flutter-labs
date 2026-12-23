import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freight/data/repository.dart';
import 'package:freight/app/features/requests.dart';

void main() {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
  final paths = <String>[];
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, next) {
        paths.add(options.path);
        final file = File('web/api/${options.path}');
        if (!file.existsSync()) {
          next.reject(DioException(requestOptions: options));
          return;
        }
        next.resolve(
          Response(
            requestOptions: options,
            data: jsonDecode(file.readAsStringSync()),
            statusCode: 200,
          ),
        );
      },
    ),
  );
  final repo = ApiTrips(dio);
  test('GET списка и проверка полей', () async {
    final trips = await repo.all();
    expect(paths.last, 'trips.json');
    expect(trips.length, 8);
    expect(trips.first.toJson()['origin'], 'Чебоксары');
  });
  test('HomeBloc возвращает ошибку, если сервер недоступен', () async {
    final failing = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) => h.reject(DioException(requestOptions: o)),
        ),
      );
    final bloc = HomeBloc(ApiTrips(failing))..add(const Load());
    expect(await bloc.stream.take(2).toList(), [
      isA<Loading>(),
      isA<Failure>(),
    ]);
    await bloc.close();
  });
}

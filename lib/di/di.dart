import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:get_it/get_it.dart';

import '../data/repository.dart';

final getIt = GetIt.instance;
void setup({bool offline = false}) {
  final log = TalkerFlutter.init();
  getIt.registerSingleton<Talker>(log);
  Bloc.observer = TalkerBlocObserver(
    talker: log,
    settings: const TalkerBlocLoggerSettings(
      printEventFullData: false,
      printStateFullData: false,
    ),
  );
  const base = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://raw.githubusercontent.com/SerRomanian/freight-flutter-labs/main/web/api/',
  );
  final dio = Dio(
    BaseOptions(
      baseUrl: base,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
    ),
  )..interceptors.add(TalkerDioLogger(talker: log));
  getIt.registerSingleton<Dio>(dio);
  getIt.registerSingleton<TripsRepository>(
    offline ? DemoTrips() : ApiTrips(dio),
  );
}

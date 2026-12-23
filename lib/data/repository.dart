import 'package:dio/dio.dart';

import 'trip.dart';
import 'sample.dart';

abstract interface class TripsRepository {
  Future<List<Trip>> all();
}

class ApiTrips implements TripsRepository {
  final Dio dio;
  ApiTrips(this.dio);
  @override
  Future<List<Trip>> all() async {
    final response = await dio.get<List<dynamic>>('trips.json');
    return response.data!
        .map((e) => Trip.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class DemoTrips implements TripsRepository {
  @override
  Future<List<Trip>> all() async => trips;
}

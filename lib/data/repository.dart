import 'package:dio/dio.dart';

import 'trip.dart';
import 'sample.dart';

abstract interface class TripsRepository {
  Future<List<Trip>> all();
  Future<Trip> byId(int id);
}

class ApiTrips implements TripsRepository {
  final Dio dio;
  @override
  Future<Trip> byId(int id) async {
    final response = await dio.get<Map<String, dynamic>>('trips/$id.json');
    final trip = Trip.fromJson(response.data!);
    if (trip.id != id) throw const FormatException('Ответ не соответствует ID');
    return trip;
  }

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
  @override
  Future<Trip> byId(int id) async => trips.firstWhere((t) => t.id == id);
}

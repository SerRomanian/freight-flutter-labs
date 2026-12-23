import 'package:json_annotation/json_annotation.dart';
part 'trip.g.dart';

@JsonSerializable()
class Trip {
  final int id, km, price;
  final double tons;
  final String origin, destination, cargo, body, note;
  const Trip({
    required this.id,
    required this.origin,
    required this.destination,
    required this.cargo,
    required this.body,
    required this.km,
    required this.tons,
    required this.price,
    required this.note,
  });
  String get route => '$origin → $destination';
  String get weight =>
      '${tons.toString().replaceFirst(RegExp(r"\.0$"), "").replaceAll(".", ",")} т';
  String get rate =>
      '${price ~/ 1000} ${(price % 1000).toString().padLeft(3, "0")} ₽';

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);
  Map<String, dynamic> toJson() => _$TripToJson(this);
}

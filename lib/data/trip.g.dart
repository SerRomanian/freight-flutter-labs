// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Trip _$TripFromJson(Map<String, dynamic> json) => Trip(
  id: (json['id'] as num).toInt(),
  origin: json['origin'] as String,
  destination: json['destination'] as String,
  cargo: json['cargo'] as String,
  body: json['body'] as String,
  km: (json['km'] as num).toInt(),
  tons: (json['tons'] as num).toDouble(),
  price: (json['price'] as num).toInt(),
  note: json['note'] as String,
);

Map<String, dynamic> _$TripToJson(Trip instance) => <String, dynamic>{
  'id': instance.id,
  'km': instance.km,
  'price': instance.price,
  'tons': instance.tons,
  'origin': instance.origin,
  'destination': instance.destination,
  'cargo': instance.cargo,
  'body': instance.body,
  'note': instance.note,
};

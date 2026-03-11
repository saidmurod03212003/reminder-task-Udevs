import 'package:calendar/domain/entities/event.dart';

class EventModel extends EventEntity {
  const EventModel({
    super.id,
    required super.name,
    required super.description,
    required super.location,
    required super.colorCode,
    required super.startTime,
    required super.endTime,
    required super.date,
  });

  factory EventModel.fromEntity(EventEntity entity) {
    return EventModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      location: entity.location,
      colorCode: entity.colorCode,
      startTime: entity.startTime,
      endTime: entity.endTime,
      date: entity.date,
    );
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      location: json['location'],
      colorCode: json['colorCode'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'colorCode': colorCode,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'date': date.toIso8601String(),
    };
  }
}

import 'package:equatable/equatable.dart';

class EventEntity extends Equatable {
  final int? id;
  final String name;
  final String description;
  final String location;
  final int colorCode;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime date;

  const EventEntity({
    this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.colorCode,
    required this.startTime,
    required this.endTime,
    required this.date,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        location,
        colorCode,
        startTime,
        endTime,
        date,
      ];
}

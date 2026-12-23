import '../core/database/tables/event_table.dart';

class EventModel {
  final int? id;
  final int personId;
  final String? eventType;
  final String title;
  final String? description;
  final String? eventDate;
  final String? eventPlace;

  const EventModel({
    this.id,
    required this.personId,
    this.eventType,
    required this.title,
    this.description,
    this.eventDate,
    this.eventPlace,
  });

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map[EventTable.colId] as int?,
      personId: (map[EventTable.colPersonId] as int?) ?? 0,
      eventType: map[EventTable.colEventType] as String?,
      title: (map[EventTable.colTitle] as String?) ?? '',
      description: map[EventTable.colDescription] as String?,
      eventDate: map[EventTable.colEventDate] as String?,
      eventPlace: map[EventTable.colEventPlace] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) EventTable.colId: id,
      EventTable.colPersonId: personId,
      EventTable.colEventType: eventType,
      EventTable.colTitle: title,
      EventTable.colDescription: description,
      EventTable.colEventDate: eventDate,
      EventTable.colEventPlace: eventPlace,
    };
  }
}

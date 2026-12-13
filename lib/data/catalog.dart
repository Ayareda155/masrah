import 'dart:convert';

import '../domain/booking.dart';

class EventModel extends Event {
  const EventModel(
    super.id,
    super.title,
    super.venue,
    super.city,
    super.date,
    super.seats,
  );
  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
    json['id'] as String,
    json['title'] as String,
    json['venue'] as String,
    json['city'] as String,
    DateTime.parse(json['date'] as String),
    (json['seat_categories'] as List)
        .map(
          (row) => SeatCategory(
            row['name'] as String,
            (row['price_egp'] as num).times100,
          ),
        )
        .toList(growable: false),
  );
}

extension on num {
  int get times100 => (this * 100).round();
}

class TicketModel extends Ticket {
  const TicketModel(super.seatId, super.status);
  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
    json['seat_id'] as String,
    TicketStatus.values.byName(json['status'] as String),
  );
}

class LocalEventRepository implements EventRepository {
  const LocalEventRepository(this.load);
  final Future<String> Function(String asset) load;
  @override
  Future<List<Event>> getEvents() async {
    final payload = jsonDecode(
      await load('assets/events_api_response.json'),
    ) as Map<String, dynamic>;
    if (payload['status'] != 'success')
      throw const FormatException('Events could not be loaded.');
    return List<Event>.unmodifiable(
      (payload['data'] as List).map(
        (row) => EventModel.fromJson(row as Map<String, dynamic>),
      ),
    );
  }
}

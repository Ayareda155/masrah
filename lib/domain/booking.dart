class SeatCategory {
  const SeatCategory(this.name, this.price);
  final String name;
  final int price;
}

class Event {
  const Event(
    this.id,
    this.title,
    this.venue,
    this.city,
    this.date,
    this.seats,
  );
  final String id, title, venue, city;
  final DateTime date;
  final List<SeatCategory> seats;
}

enum TicketStatus { pending, confirmed }

class Ticket {
  const Ticket(this.seatId, this.status);
  final String seatId;
  final TicketStatus status;
}

class BookingRequest {
  const BookingRequest(
    this.eventId,
    this.seatId,
    this.base,
    this.payment, {
    this.parking = false,
    this.merchandise = false,
  });
  final String eventId, seatId, payment;
  final int base;
  final bool parking, merchandise;
}

class BookingBuilder {
  BookingBuilder(this.event, this.seat, this.payment);
  final Event event;
  final SeatCategory seat;
  final String payment;
  bool parking = false, merchandise = false;
  BookingRequest build() => BookingRequest(
    event.id,
    '${event.id}/${seat.name}/demo-01',
    seat.price,
    payment,
    parking: parking,
    merchandise: merchandise,
  );
}

abstract interface class EventRepository {
  Future<List<Event>> getEvents();
}

class GetEventsUseCase {
  const GetEventsUseCase(this.repository);
  final EventRepository repository;
  Future<List<Event>> call() => repository.getEvents();
}

class Quote {
  const Quote(this.base, this.vat, this.fee);
  final int base, vat, fee;
  int get total => base + vat + fee;
}

int basisPoints(int value, int rate) => (value * rate + 5000) ~/ 10000;

abstract interface class PaymentProcessor {
  int fee(int base);
  int? get limit;
}

class PaymentMethodFactory {
  PaymentMethodFactory(Map<String, PaymentProcessor Function()> factories)
    : _factories = Map.unmodifiable(factories);
  final Map<String, PaymentProcessor Function()> _factories;
  List<String> get methods => List.unmodifiable(_factories.keys);
  PaymentProcessor create(String name) =>
      (_factories[name] ?? (throw ArgumentError.value(name, 'method')))();
}

class CalculateTicketPriceUseCase {
  const CalculateTicketPriceUseCase(this.factory);
  final PaymentMethodFactory factory;
  Quote call(BookingRequest request) {
    if (request.base <= 0) throw const FormatException('Invalid seat price.');
    final processor = factory.create(request.payment);
    final quote = Quote(
      request.base,
      basisPoints(request.base, 1400),
      processor.fee(request.base),
    );
    if (processor.limit case final int max when quote.total > max)
      throw const FormatException(
        'This payment method cannot cover the quoted total.',
      );
    return quote;
  }
}

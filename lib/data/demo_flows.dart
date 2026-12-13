import '../domain/booking.dart';
import '../domain/reservations.dart';

class DemoFawry implements DemoFlow {
  int _sequence = 100000000;
  @override
  PaymentInput get example =>
      const FawryInput('01100000000', 'fixture@example.invalid');
  @override
  Duration get hold => const Duration(hours: 24);
  @override
  ReservationResult run(
    String seat,
    ReservationLedger ledger,
    DateTime now,
  ) => ReservationResult(
    Ticket(seat, TicketStatus.pending),
    'Simulation: Fawry reference ${_sequence++}. Seat held for 24 hours. No payment collected.',
  );
}

class DemoCard implements DemoFlow {
  @override
  PaymentInput get example =>
      const CardInput('4242424242424242', '12/39', '123');
  @override
  Duration get hold => const Duration(minutes: 5);
  @override
  ReservationResult run(String seat, ReservationLedger ledger, DateTime now) =>
      ReservationResult(
        Ticket(seat, TicketStatus.pending),
        'Simulation: bank verification required before confirming. No request was sent.',
      );
}

class DemoVodafone implements DemoFlow {
  @override
  PaymentInput get example => const VodafoneInput('01000000000');
  @override
  Duration get hold => const Duration(minutes: 5);
  @override
  ReservationResult run(String seat, ReservationLedger ledger, DateTime now) =>
      ReservationResult(
        Ticket(seat, TicketStatus.pending),
        'Simulation: awaiting wallet authorization. No phone notification was sent.',
      );
}

class DemoWallet implements DemoFlow {
  @override
  PaymentInput get example =>
      const WalletInput('MASRAHDEMO2026ABCDEFGHIJ', meeza: true);
  @override
  Duration get hold => const Duration(minutes: 5);
  @override
  ReservationResult run(String seat, ReservationLedger ledger, DateTime now) {
    ledger.confirm(seat, now);
    return ReservationResult(
      Ticket(seat, TicketStatus.confirmed),
      'Simulation: test wallet booking confirmed. No charge made.',
    );
  }
}

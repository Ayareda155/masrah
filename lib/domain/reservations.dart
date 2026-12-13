import 'booking.dart';

class InvalidWalletProviderException extends FormatException {
  const InvalidWalletProviderException()
    : super('Vodafone Cash requires an 010 number.');
}

abstract interface class PaymentInput {
  void validate(DateTime now);
}

class CardInput implements PaymentInput {
  const CardInput(this.number, this.expiry, this.cvv);
  final String number, expiry, cvv;
  @override
  void validate(DateTime now) {
    if (!RegExp(r'^\d{16}$').hasMatch(number))
      throw const FormatException('Use a 16-digit test card.');
    var sum = 0;
    for (var i = 0; i < number.length; i++) {
      var digit = int.parse(number[i]);
      if (i.isEven) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    if (sum % 10 != 0)
      throw const FormatException(
        'The test card number does not pass its checksum.',
      );
    final date = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(expiry);
    if (date == null) throw const FormatException('Use MM/YY for the expiry.');
    final month = int.parse(date.group(1)!);
    final year = 2000 + int.parse(date.group(2)!);
    if (year < now.year || (year == now.year && month < now.month))
      throw const FormatException('The card has expired.');
    if (!RegExp(r'^\d{3}$').hasMatch(cvv))
      throw const FormatException('Use a three-digit test CVV.');
  }
}

class FawryInput implements PaymentInput {
  const FawryInput(this.mobile, this.email);
  final String mobile, email;
  @override
  void validate(DateTime now) {
    if (!RegExp(r'^01[0125]\d{8}$').hasMatch(mobile))
      throw const FormatException(
        'Use an 11-digit Egyptian test mobile number.',
      );
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email))
      throw const FormatException('Use a valid test email.');
  }
}

class VodafoneInput implements PaymentInput {
  const VodafoneInput(this.mobile);
  final String mobile;
  @override
  void validate(DateTime now) {
    if (!RegExp(r'^\d{11}$').hasMatch(mobile))
      throw const FormatException('Use an 11-digit test mobile number.');
    if (!mobile.startsWith('010')) throw const InvalidWalletProviderException();
  }
}

class WalletInput implements PaymentInput {
  const WalletInput(this.token, {this.meeza = false});
  final String token;
  final bool meeza;
  @override
  void validate(DateTime now) {
    if (token.trim().isEmpty)
      throw const FormatException('Provide a test wallet token.');
    if (meeza && !RegExp(r'^[a-zA-Z0-9]{24}$').hasMatch(token))
      throw const FormatException(
        'The Meeza test token needs 24 letters or digits.',
      );
  }
}

class ReservationLedger {
  final Map<String, DateTime> _held = {};
  final Set<String> _booked = {};
  bool acquire(String seat, DateTime now, Duration ttl) {
    if (_booked.contains(seat) || (_held[seat]?.isAfter(now) ?? false))
      return false;
    _held[seat] = now.add(ttl);
    return true;
  }

  void release(String seat) => _held.remove(seat);
  void confirm(String seat, DateTime now) {
    if (!(_held[seat]?.isAfter(now) ?? false))
      throw const FormatException('This test seat hold has expired.');
    _held.remove(seat);
    _booked.add(seat);
  }
}

class ReservationResult {
  const ReservationResult(this.ticket, this.message);
  final Ticket ticket;
  final String message;
}

abstract interface class DemoFlow {
  PaymentInput get example;
  Duration get hold;
  ReservationResult run(String seat, ReservationLedger ledger, DateTime now);
}

class BookDemoSeat {
  const BookDemoSeat(this.quote, this.ledger, this.flows, this.now);
  final CalculateTicketPriceUseCase quote;
  final ReservationLedger ledger;
  final Map<String, DemoFlow> flows;
  final DateTime Function() now;
  ReservationResult call(BookingRequest request, {PaymentInput? input}) {
    final time = now();
    final flow = flows[request.payment];
    if (flow == null)
      throw const FormatException(
        'This demo payment method is not registered.',
      );
    quote(request);
    final credentials = input ?? flow.example;
    if (credentials.runtimeType != flow.example.runtimeType)
      throw const FormatException(
        'Use inputs for the selected payment method.',
      );
    credentials.validate(time);
    if (!ledger.acquire(request.seatId, time, flow.hold))
      throw const FormatException('This demo seat is already held or booked.');
    try {
      return flow.run(request.seatId, ledger, time);
    } catch (_) {
      ledger.release(request.seatId);
      rethrow;
    }
  }
}

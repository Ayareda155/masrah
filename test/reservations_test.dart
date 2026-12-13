import 'package:flutter_test/flutter_test.dart';
import 'package:masrah_v2/data/demo_flows.dart';
import 'package:masrah_v2/domain/booking.dart';
import 'package:masrah_v2/domain/reservations.dart';

class FlatFee implements PaymentProcessor {
  @override
  int fee(int base) => 500;
  @override
  int? get limit => null;
}

void main() {
  final sampleTime = DateTime(2026, 12, 13);
  test('sample inputs pass each offline validation', () {
    for (final demo in [
      DemoCard(),
      DemoFawry(),
      DemoVodafone(),
      DemoWallet(),
    ]) {
      demo.example.validate(sampleTime);
    }
  });
  test('rejects invalid credentials and a different provider', () {
    expect(
      () => const CardInput(
        '4242424242424241',
        '12/39',
        '123',
      ).validate(sampleTime),
      throwsFormatException,
    );
    expect(
      () => const CardInput(
        '4242424242424242',
        '11/26',
        '123',
      ).validate(sampleTime),
      throwsFormatException,
    );
    expect(
      () => const FawryInput('01100000000', 'bad-email').validate(sampleTime),
      throwsFormatException,
    );
    expect(
      () => const VodafoneInput('01100000000').validate(sampleTime),
      throwsA(isA<InvalidWalletProviderException>()),
    );
    expect(
      () => const WalletInput('abc', meeza: true).validate(sampleTime),
      throwsFormatException,
    );
  });
  test('Fawry holds the seat and releases it on expiry', () {
    var t = sampleTime;
    final book = BookDemoSeat(
      CalculateTicketPriceUseCase(PaymentMethodFactory({'Fawry': FlatFee.new})),
      ReservationLedger(),
      {'Fawry': DemoFawry()},
      () => t,
    );
    const request = BookingRequest('demo', 'seat1', 100000, 'Fawry');
    expect(book(request).ticket.status, TicketStatus.pending);
    expect(() => book(request), throwsFormatException);
    t = t.add(const Duration(hours: 24));
    expect(book(request).ticket.status, TicketStatus.pending);
  });
}

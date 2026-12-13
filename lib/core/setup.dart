import 'dart:math';

import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../domain/booking.dart';

class _Config {
  _Config._();
  static final instance = _Config._();
  final Map<String, PaymentProcessor Function()> processors = Map.unmodifiable({
    'Credit Card': _Card.new,
    'Fawry': _Fawry.new,
    'Vodafone Cash': _Vodafone.new,
    'Digital Wallet': _Wallet.new,
  });
}

class _Card implements PaymentProcessor {
  @override
  int get limit => 2000000;
  @override
  int fee(int base) => basisPoints(base, 250) + 200;
}

class _Fawry implements PaymentProcessor {
  @override
  int? get limit => null;
  @override
  int fee(int base) => base < 50000
      ? 500
      : base < 200000
      ? 1000
      : 2500;
}

class _Vodafone implements PaymentProcessor {
  @override
  int get limit => 1000000;
  @override
  int fee(int base) => min(basisPoints(base, 100), 2000);
}

class _Wallet implements PaymentProcessor {
  @override
  int get limit => 500000;
  @override
  int fee(int base) => basisPoints(base, 150);
}

({
  GetEventsUseCase events,
  CalculateTicketPriceUseCase quote,
  List<String> methods,
})
setup() {
  final factory = PaymentMethodFactory(_Config.instance.processors);
  return (
    events: GetEventsUseCase(LocalEventRepository(rootBundle.loadString)),
    quote: CalculateTicketPriceUseCase(factory),
    methods: factory.methods,
  );
}

# Masrah V2 | Ticket quote prototype

Run `flutter pub get`, then `flutter run`. For the web: `flutter run -d chrome`. The app reads two fictional events from a local JSON fixture. Select an event, a seat category and a payment method to see the quote, then tap Try demo booking. The demo uses built-in test details. Do not enter real payment credentials.

## Layers

- `lib/domain/booking.dart`: event and ticket entities, booking builder, repository interface, fee contract and quote use case. It does not import Flutter.
- `lib/data/catalog.dart`: models and JSON parser for the current catalog format.
- `lib/core/setup.dart`: configuration singleton and constructor wiring. The UI gets an event use case, a quote use case and labels for the supported methods.
- `lib/presentation/pages.dart`: event list and quote screen. Prices are displayed here but calculated in the domain.

## Add a payment method

Implement `PaymentProcessor` in a new file. Return its fee in piastres and its maximum transaction total, if any. Register its creation function under a user-facing label in the configuration map and add boundary cases to the quote test. The dropdown gets its labels from this map, so it does not need a change.

## What was verified

Built for web with Flutter 3.50.3 and opened in Chrome. The event list loaded. The 800 EGP Bronze ticket showed 112 EGP VAT, 22 EGP credit-card fees and a 934 EGP total. Extras are saved on the quote request only because their prices are not in the brief.

## Checks and limits

The booking demo validates sample card, Fawry, Vodafone Cash and wallet inputs and holds a local demo seat before simulating a payment result. Fawry seats expire after 24 hours in the in-memory ledger. The tests check bad inputs, duplicate holds and expiry. The ledger resets when the app restarts; it is not shared between devices. There are no live payment calls, SMS pushes, 3D Secure redirects or transaction polling. Native Android/iOS operation has not been verified.

This public repository excludes original course attachments and uses a fictional fixture.

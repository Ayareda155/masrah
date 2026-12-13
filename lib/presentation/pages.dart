import 'package:flutter/material.dart';

import '../domain/booking.dart';
import '../domain/reservations.dart';

String _amount(int piastres) => '${(piastres / 100).toStringAsFixed(2)} EGP';

class EventListPage extends StatefulWidget {
  const EventListPage({
    super.key,
    required this.load,
    required this.quote,
    required this.book,
    required this.methods,
  });
  final GetEventsUseCase load;
  final CalculateTicketPriceUseCase quote;
  final BookDemoSeat book;
  final List<String> methods;
  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  late Future<List<Event>> events;
  @override
  void initState() {
    super.initState();
    events = widget.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Masrah | Live events')),
    body: FutureBuilder<List<Event>>(
      future: events,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(
            child: FilledButton(
              onPressed: () => setState(() => events = widget.load()),
              child: const Text('Could not load events. Retry'),
            ),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final rows = snapshot.data!;
        if (rows.isEmpty)
          return const Center(child: Text('No upcoming events.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final event = rows[index];
            return Card(
              child: ListTile(
                title: Text(event.title),
                subtitle: Text('${event.venue}, ${event.city}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutPage(
                      event: event,
                      quote: widget.quote,
                      book: widget.book,
                      methods: widget.methods,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.event,
    required this.quote,
    required this.book,
    required this.methods,
  });
  final Event event;
  final CalculateTicketPriceUseCase quote;
  final BookDemoSeat book;
  final List<String> methods;
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late SeatCategory seat;
  late String method;
  bool parking = false, merch = false;
  Quote? quote;
  String? error;
  @override
  void initState() {
    super.initState();
    seat = widget.event.seats.first;
    method = widget.methods.first;
    _update();
  }

  BookingRequest get _request =>
      (BookingBuilder(widget.event, seat, method)
            ..parking = parking
            ..merchandise = merch)
          .build();

  void _bookDemo() {
    String message;
    try {
      message = widget.book(_request).message;
    } on FormatException catch (e) {
      message = e.message;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _update() {
    try {
      quote = widget.quote(_request);
      error = null;
    } on FormatException catch (e) {
      quote = null;
      error = e.message;
    }
  }

  void _choose(VoidCallback change) => setState(() {
    change();
    _update();
  });
  @override
  Widget build(BuildContext context) {
    final current = quote;
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket quote')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.event.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<SeatCategory>(
            initialValue: seat,
            decoration: const InputDecoration(labelText: 'Seat category'),
            items: widget.event.seats
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text('${s.name} · ${_amount(s.price)}'),
                  ),
                )
                .toList(),
            onChanged: (s) {
              if (s != null) _choose(() => seat = s);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: method,
            decoration: const InputDecoration(labelText: 'Payment method'),
            items: widget.methods
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (m) {
              if (m != null) _choose(() => method = m);
            },
          ),
          SwitchListTile(
            title: const Text('VIP parking request'),
            value: parking,
            onChanged: (v) => _choose(() => parking = v),
          ),
          SwitchListTile(
            title: const Text('Merchandise request'),
            value: merch,
            onChanged: (v) => _choose(() => merch = v),
          ),
          const Text('Extras are noted only. No prices were supplied.'),
          const SizedBox(height: 12),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (current != null) ...[
            ListTile(
              title: const Text('Ticket'),
              trailing: Text(_amount(current.base)),
            ),
            ListTile(
              title: const Text('VAT'),
              trailing: Text(_amount(current.vat)),
            ),
            ListTile(
              title: const Text('Gateway fee'),
              trailing: Text(_amount(current.fee)),
            ),
            ListTile(
              title: const Text('Total'),
              trailing: Text(_amount(current.total)),
            ),
          ],
          const Text(
            'Simulation only. Uses sample payment details. No real charge or reservation.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: current == null ? null : _bookDemo,
            child: const Text('Try demo booking'),
          ),
        ],
      ),
    );
  }
}

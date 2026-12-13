import 'package:flutter/material.dart';

import 'core/setup.dart';
import 'presentation/pages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final services = setup();
  runApp(
    MaterialApp(
      title: 'Masrah',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF17685F)),
      home: EventListPage(
        load: services.events,
        quote: services.quote,
        book: services.book,
        methods: services.methods,
      ),
    ),
  );
}

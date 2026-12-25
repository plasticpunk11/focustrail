import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final ProviderContainer container = ProviderContainer();
  warmUpApp(container);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const FocusTrailApp(),
    ),
  );
}

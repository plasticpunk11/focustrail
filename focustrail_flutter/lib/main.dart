import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/error_boundary.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final ProviderContainer container = ProviderContainer();
  runGuardedApp(() {
    installAppErrorHandlers();
    warmUpApp(container);
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
  });
}

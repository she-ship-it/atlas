import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'services/local_storage.dart';
import 'services/persistence_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorage.init();

  runApp(
    ProviderScope(
      observers: <ProviderObserver>[PersistenceObserver()],
      child: const AtlasApp(),
    ),
  );
}

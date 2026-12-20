import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/bootstrap.dart';
import 'app/session.dart';
import 'features/events/presentation/event_model.dart';
import 'app/router.dart';
import 'core/theme/theme.dart';
import 'core/widgets/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final (account, profiles, events) = await bootstrap();
    runApp(
      ProviderScope(
        overrides: [
          eventsProvider.overrideWithValue(events),
          accountProvider.overrideWithValue(account),
          profilesProvider.overrideWithValue(profiles),
        ],
        child: const DugunPlan(),
      ),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: DPScaffold(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Firebase başlatılamadı. Android yapılandırmasını kontrol et.',
              ),
              DPButton('Tekrar dene', main),
            ],
          ),
        ),
      ),
    );
  }
}

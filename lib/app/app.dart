import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/theme.dart';
import '../features/account/presentation/account_controller.dart';
import 'bootstrap.dart';
import 'coast.dart';
import 'router.dart';
import 'session.dart';

const ivory = Palette.ivory;
const burgundy = Palette.burgundy;

/// Uygulama kabuğu (P-3.2). Kendi ProviderScope'unu kurar; böylece
/// const DugunPlanApp() tek başına P01 açılış sayfasını gösterir.
class DugunPlanApp extends StatelessWidget {
  const DugunPlanApp({super.key, this.bootstrap, this.overrides = const []});

  final FirebaseBootstrap? bootstrap;
  final List<Override> overrides;

  /// Başlatılmamış bootstrap: durum starting kalır.
  static final _idle = FirebaseBootstrap();

  @override
  Widget build(BuildContext context) => ProviderScope(
    // Otomatik yeniden deneme kapalı; yalnız "Tekrar dene" yeniden dener.
    retry: (_, _) => null,
    overrides: [
      bootstrapProvider.overrideWithValue(bootstrap ?? _idle),
      ...overrides,
    ],
    child: const _Shell(),
  );
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell();

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  late final AppRouter _router = AppRouter(
    ref.read(sessionProvider),
    ref.read(accountControllerProvider),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'DüğünPlan',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router.config,
  );
}

/// "/" yolu: Firebase ve oturum okunana kadar P01 açılış sayfası.
class OpeningRoute extends ConsumerWidget {
  const OpeningRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(bootstrapProvider);
    return ValueListenableBuilder(
      valueListenable: bootstrap,
      builder: (context, status, _) => OpeningPage(
        failed: status == FirebaseStatus.failed,
        onRetry: bootstrap.retry,
      ),
    );
  }
}

/// P01 açılış sayfası. P-3.2: Firebase başlatılamazsa içerik aynen kalır,
/// altına bağlantı metni ve "Tekrar dene" eklenir. Animasyon yoktur.
class OpeningPage extends StatelessWidget {
  const OpeningPage({super.key, this.failed = false, this.onRetry});

  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: (MediaQuery.sizeOf(context).height * .32).clamp(
                      160,
                      252,
                    ),
                    child: const AspectRatio(
                      aspectRatio: 260 / 300,
                      child: CustomPaint(painter: Coast()),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: const Text(
                    'DüğünPlan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      color: burgundy,
                      fontSize: 32,
                      height: 1.15,
                      letterSpacing: -.65,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const SizedBox(
                  width: 228,
                  child: Text(
                    'Düğün hazırlıklarını tek yerden planla.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: Color(0xff282428),
                    ),
                  ),
                ),
                if (failed) ...[
                  const SizedBox(height: 24),
                  Semantics(
                    liveRegion: true,
                    child: const Text(
                      'Bağlantı kurulamadı.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Palette.ink),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 160),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(160, 48),
                      ),
                      onPressed: onRetry,
                      child: const Text('Tekrar dene'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

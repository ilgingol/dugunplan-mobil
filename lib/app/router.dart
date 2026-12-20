import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/theme.dart';
import '../core/widgets/shared.dart';
import '../features/auth/domain/account.dart';
import '../features/auth/presentation/account_page.dart';
import 'session.dart';

const routes = {
  '/login': 'Giriş',
  '/register': 'Kayıt',
  '/verify-email': 'Doğrulama',
  '/profile': 'Profil',
  '/home': 'Ana Sayfa',
  '/events/edit/:id': 'Düğün',
  '/organizer': 'Organizasyonlar',
  '/events/:id/budget': 'Bütçe',
  '/events/:id/guests': 'Davetliler',
  '/events/:id/guests/edit/:guestId': 'Davetli',
  '/events/:id/tables': 'Masalar',
  '/events/:id/tasks': 'Görevler',
  '/vendors': 'Tedarikçiler',
  '/vendors/:id': 'Tedarikçi',
  '/vendor': 'Tedarikçi paneli',
  '/events/:id/quotes': 'Teklifler',
  '/admin': 'Yönetim',
};
String? guard(Stage stage, String path) => switch (stage) {
  Stage.signedOut => {'/login', '/register'}.contains(path) ? null : '/login',
  Stage.unverified => path == '/verify-email' ? null : '/verify-email',
  Stage.verified => path == '/profile' ? null : '/profile',
};
final routerProvider = Provider<GoRouter>((ref) {
  final stage = ref.watch(sessionProvider).asData?.value ?? Stage.signedOut;
  final router = GoRouter(
    initialLocation: '/login',
    redirect: (_, s) => guard(stage, s.uri.path),
    routes: [
      for (final item in routes.entries)
        GoRoute(
          path: item.key,
          builder: (context, s) {
            if ({'/login', '/register', '/verify-email'}.contains(item.key)) {
              return AccountPage(item.key, key: ValueKey(item.key));
            }
            return DPScaffold(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.value,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  const Text('Bu ekran geliştirme aşamasında.'),
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (_, r, child) => DPButton('Çıkış yap', () async {
                      final ok = await r
                          .read(actionProvider.notifier)
                          .run((a) => a.logout());
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Çıkış yapılamadı.')),
                        );
                      }
                    }, busy: r.watch(actionProvider).isLoading),
                  ),
                ],
              ),
            );
          },
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

// P-1.7 — Tekrar deneme doğrudan kimlik akışını yeniler.
class DugunPlan extends ConsumerWidget {
  const DugunPlan({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'DüğünPlan',
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => AsyncStateView<Stage>(
        state,
        (_) => child!,
        () => ref.invalidate(identityProvider),
        empty: const SizedBox.shrink(),
        isEmpty: (_) => false,
      ),
    );
  }
}

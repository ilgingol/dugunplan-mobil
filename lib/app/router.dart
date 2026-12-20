import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/theme.dart';
import '../core/widgets/shared.dart';
import '../features/auth/domain/account.dart';
import '../features/auth/presentation/account_page.dart';
import '../features/profile/presentation/profile_page.dart';
import 'session.dart';
import '../features/events/presentation/event_pages.dart';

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
// P-4.3, P-4.4
String? guard(Stage stage, String path, [String? role]) => switch (stage) {
  Stage.signedOut => {'/login', '/register'}.contains(path) ? null : '/login',
  Stage.unverified => path == '/verify-email' ? null : '/verify-email',
  Stage.verified =>
    path == '/profile' ||
            role == 'couple' &&
                (path == '/home' ||
                    RegExp(r'^/events/edit/(new|[A-Za-z0-9]{20})$')
                        .hasMatch(path)) ||
            role == 'organizer' && path == '/organizer'
        ? null
        : '/profile',
};
final routerProvider = Provider<GoRouter>((ref) {
  final stage = ref.watch(sessionProvider).asData?.value ?? Stage.signedOut;
  final uid = ref.watch(identityProvider).asData?.value?.uid;
  final role = stage != Stage.verified || uid == null
      ? null
      : ref.watch(
          profileProvider(uid).select((s) {
            final p = s.asData?.value;
            return p != null && p.active && p.id == uid ? p.role : null;
          }),
        );
  final router = GoRouter(
    initialLocation: '/login',
    redirect: (_, s) => guard(stage, s.uri.path, role),
    routes: [
      for (final item in routes.entries)
        GoRoute(
          path: item.key,
          builder: (context, s) {
            if ({'/login', '/register', '/verify-email'}.contains(item.key)) {
              return AccountPage(item.key, key: ValueKey(item.key));
            }
            if (item.key == '/home' || item.key == '/organizer') {
              return EventList(
                uid!,
                item.key == '/organizer',
                key: ValueKey((uid, role)),
              );
            }
            if (item.key == '/events/edit/:id') {
              return EventEditor(
                s.pathParameters['id']!,
                key: ValueKey((uid, s.pathParameters['id'])),
              );
            }
            if (item.key == '/profile') return const ProfilePage();
            return const SizedBox.shrink();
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

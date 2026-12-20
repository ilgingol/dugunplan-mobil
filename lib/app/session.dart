// P-3.1, P-3.2, P-3.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/domain/account.dart';
import '../features/auth/domain/users.dart';

final accountProvider = Provider<Account>(
  (ref) => throw StateError('Hesap servisi eksik'),
);
final profilesProvider = Provider<UserProfileRepository>(
  (ref) => throw StateError('Profil servisi eksik'),
);
final identityProvider = StreamProvider<Identity?>(
  (ref) => ref.watch(accountProvider).watch(),
);
final sessionProvider = Provider<AsyncValue<Stage>>(
  (ref) => ref
      .watch(identityProvider)
      .whenData(
        (u) => u == null
            ? Stage.signedOut
            : u.verified
            ? Stage.verified
            : Stage.unverified,
      ),
);
final profileProvider = StreamProvider.autoDispose.family<UserProfile?, String>(
  (ref, uid) => ref.watch(profilesProvider).watch(uid),
);
final actionProvider =
    NotifierProvider.autoDispose<AccountActions, AsyncValue<void>>(
      AccountActions.new,
    );

class AccountActions extends AutoDisposeNotifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);
  Future<bool> run(Future<void> Function(Account) action) async {
    if (state.isLoading) return false;
    final hold = ref.keepAlive();
    state = const AsyncLoading();
    try {
      state = await AsyncValue.guard(() => action(ref.read(accountProvider)));
      return !state.hasError;
    } finally {
      hold.close();
    }
  }

  Future<void> register(
    Account api,
    String email,
    String pass,
    String name,
    String desired,
  ) async {
    if (validateName(name) != null || !roles.containsKey(desired)) {
      throw const AccountFailure('Ad ve rol seçimini kontrol et.');
    }
    final profiles = ref.read(profilesProvider);
    final user = await api.register(email, pass);
    try {
      await api.resend();
    } finally {
      try {
        await profiles.create(user.uid, user.email, name, desired);
      } catch (_) {
        throw const AccountFailure(
          'Hesabın açıldı. E-postanı doğruladıktan sonra eksik profili tamamlayabilirsin.',
        );
      }
    }
  }

  Future<bool> save(
    Identity user,
    String name,
    String desired, {
    required bool missing,
  }) => run((_) async {
    if (ref.read(identityProvider).asData?.value != user ||
        !user.verified ||
        validateName(name) != null ||
        !roles.containsKey(desired)) {
      throw const AccountFailure('Profil bilgilerini kontrol et.');
    }
    final repo = ref.read(profilesProvider);
    if (missing) {
      await repo.create(user.uid, user.email, name, desired);
    } else {
      await repo.updateDisplayName(user.uid, name);
    }
  });
}

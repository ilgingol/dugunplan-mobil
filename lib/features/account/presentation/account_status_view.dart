import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../domain/profile_repository.dart';
import 'account_controller.dart';
import 'register_screen.dart';
import 'texts.dart';
import 'widgets/account_widgets.dart';

/// /durum yolu: etkin olmayan hesap, profil hatası ve profil tamamlama
/// (P-3.11). Bu görünümler ayrı ekran sayılmaz.
class AccountStatusView extends ConsumerWidget {
  const AccountStatusView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final account = ref.read(accountControllerProvider);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => switch (session.state.status) {
        SessionStatus.inactive => AccountScaffold(
          title: 'Hesap etkin değil',
          children: [
            const SizedBox(height: 16),
            const StatusIcon(Icons.lock_outline),
            const SizedBox(height: 16),
            const Text(
              'Hesabın şu anda etkin değil. Yöneticiyle iletişime geç.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Palette.ink),
            ),
            const SizedBox(height: 20),
            SecondaryButton(label: 'Çıkış yap', onPressed: account.signOut),
          ],
        ),
        SessionStatus.profileError => AccountScaffold(
          title: 'Profil okunamadı',
          children: [
            const SizedBox(height: 16),
            const StatusIcon(Icons.error_outline),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                profileMessage(session.state.failure ?? ProfileFailure.unknown),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Palette.ink),
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Tekrar dene',
              onPressed: session.retryProfile,
            ),
            const SizedBox(height: 8),
            SecondaryButton(label: 'Çıkış yap', onPressed: account.signOut),
          ],
        ),
        SessionStatus.profileMissing => const ProfileCompletionView(),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

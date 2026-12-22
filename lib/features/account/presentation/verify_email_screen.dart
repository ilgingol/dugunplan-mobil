import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import 'account_controller.dart';
import 'verify_email_view_model.dart';
import 'widgets/account_widgets.dart';

/// S03 E-posta doğrulama (P-3.10).
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with WidgetsBindingObserver {
  late final AccountController _account = ref.read(accountControllerProvider);
  late final VerifyEmailViewModel _vm = VerifyEmailViewModel(_account);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _vm.silentCheck();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.read(sessionProvider).state.user?.email ?? '';
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, _account]),
      builder: (context, _) {
        final cooldown = _account.resendCooldown;
        final resendLabel = cooldown > 0
            ? 'Tekrar gönder ($cooldown)'
            : 'Bağlantıyı tekrar gönder';
        return AccountScaffold(
          title: 'E-postanı doğrula',
          children: [
            const SizedBox(height: 16),
            const StatusIcon(Icons.mark_email_read_outlined),
            const SizedBox(height: 16),
            Text(
              '$email adresine bir doğrulama bağlantısı gönderdik. '
              'Bağlantıyı açtıktan sonra Doğruladım düğmesine dokun.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Palette.ink),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gelen kutunda yoksa istenmeyen e-posta klasörüne bak.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Palette.muted),
            ),
            if (_vm.error != null) ...[
              const SizedBox(height: 12),
              ErrorBox(_vm.error!),
            ],
            if (_vm.note != null) ...[
              const SizedBox(height: 12),
              InfoNote(_vm.note!),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Doğruladım',
              busyLabel: 'Denetleniyor',
              busy: _vm.running == VerifyAction.check,
              onPressed: _vm.busy ? null : _vm.check,
            ),
            const SizedBox(height: 8),
            // Sayaç her saniye ekran okuyucuya duyurulmaz.
            SecondaryButton(
              label: resendLabel,
              busyLabel: 'Gönderiliyor',
              busy: _vm.running == VerifyAction.resend,
              onPressed: _vm.busy || cooldown > 0 ? null : _vm.resend,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _vm.busy ? null : _account.signOut,
                child: const Text('Çıkış yap'),
              ),
            ),
          ],
        );
      },
    );
  }
}

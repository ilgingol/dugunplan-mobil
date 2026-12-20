// P-3.5
import '../../../core/widgets/atelier.dart';
import '../../../core/theme/theme.dart';
// P-3.1, P-3.2 — İzlenebilirlik eşleştirmesi (20.12.2026).
// P-3.6, P-3.7, P-1.5

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/session.dart';
import '../../../core/widgets/shared.dart';
import '../domain/account.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage(this.path, {super.key});
  final String path;
  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  final email = TextEditingController(), password = TextEditingController();
  final name = TextEditingController();
  String desired = "couple";
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit(
    Future<void> Function(Account) action, [
    String? message,
  ]) async {
    final ok = await ref.read(actionProvider.notifier).run(action);
    if (!mounted) return;
    if (!ok || message != null) {
      final error = ref.read(actionProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? message!
                : error is AccountFailure
                ? error.message
                : 'İşlem tamamlanamadı. Bilgilerini ve bağlantını kontrol et.',
          ),
        ),
      );
    }
  }

  String? checkEmail(String? v) =>
      (v?.trim().length ?? 0) <= 120 &&
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
      ? null
      : 'Geçerli bir e-posta gir.';
  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(actionProvider).isLoading;
    final signup = widget.path == '/register',
        verify = widget.path == '/verify-email';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: MediaQuery.viewInsetsOf(context).bottom > 0
                        ? 122
                        : signup || verify
                        ? 175
                        : (MediaQuery.sizeOf(context).height * .45).clamp(
                            220.0,
                            435.0,
                          ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: 500,
                              height: 248,
                              child: Image.asset(
                                'assets/story.png',
                                fit: BoxFit.cover,
                                alignment: signup || verify
                                    ? Alignment.bottomCenter
                                    : Alignment.topCenter,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                        if (!signup && !verify) ...[
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black54],
                                stops: [.5, 1],
                              ),
                            ),
                          ),
                          const Positioned(
                            left: 20,
                            right: 20,
                            bottom: 35,
                            child: Signature(light: true),
                          ),
                        ],
                        if (signup)
                          Positioned(
                            left: 12,
                            top: 10,
                            child: IconButton.filledTonal(
                              tooltip: 'Girişe dön',
                              onPressed: busy
                                  ? null
                                  : () => context.go('/login'),
                              icon: const Icon(Icons.arrow_back),
                            ),
                          ),
                        const SheetEdge(),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(21, 6, 21, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (verify) ...[
                          const Icon(
                            Icons.mark_email_unread_outlined,
                            size: 36,
                            color: AppColors.wine,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'E-postanı doğrula',
                            style: AppTypography.serif(24),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          if (ref.watch(actionProvider).error
                              case AccountFailure failure)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                failure.message,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          const Text(
                            'E-postandaki doğrulama bağlantısını aç, ardından doğrulamayı kontrol et.',
                          ),
                          const SizedBox(height: 16),
                          DPButton(
                            'Doğrulamayı kontrol et',
                            () => submit((a) => a.refresh()),
                            busy: busy,
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => submit(
                                    (a) => a.resend(),
                                    'Doğrulama bağlantısı gönderildi.',
                                  ),
                            child: const Text('Bağlantıyı tekrar gönder'),
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => submit((a) => a.logout()),
                            child: const Text('Çıkış yap'),
                          ),
                        ] else ...[
                          Form(
                            key: form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  signup
                                      ? 'Hesap oluştur'
                                      : 'Tekrar hoş geldin',
                                  style: AppTypography.serif(28),
                                ),
                                if (!signup) ...[
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Planına kaldığın yerden devam et.',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                if (signup) ...[
                                  const Text(
                                    'Nasıl kullanacaksın?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _RoleCards(
                                    desired,
                                    busy
                                        ? null
                                        : (v) => setState(() => desired = v),
                                  ),
                                  const SizedBox(height: 10),
                                  const Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 17,
                                        color: AppColors.muted,
                                      ),
                                      SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          'Hesabın çift olarak açılır. Organizatör ve tedarikçi rolleri onay gerektirir.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  DPTextField('Ad soyad', name, validateName),
                                  const SizedBox(height: 12),
                                ],
                                DPTextField(
                                  'E-posta',
                                  email,
                                  checkEmail,
                                  email: true,
                                ),
                                const SizedBox(height: 12),
                                DPTextField(
                                  'Şifre',
                                  password,
                                  (v) => (v ?? '').length < 6
                                      ? 'En az 6 karakter gir.'
                                      : null,
                                  secret: true,
                                ),
                                const SizedBox(height: 16),
                                if (!signup)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: busy
                                          ? null
                                          : () {
                                              if (checkEmail(email.text) !=
                                                  null) {
                                                form.currentState!.validate();
                                                return;
                                              }
                                              submit(
                                                (a) =>
                                                    a.reset(email.text.trim()),
                                                'Kayıtlı bir hesap varsa sıfırlama bağlantısı gönderilecek.',
                                              );
                                            },
                                      child: const Text('Şifremi unuttum'),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                DPButton(signup ? 'Kayıt ol' : 'Giriş yap', () {
                                  if (form.currentState!.validate()) {
                                    final mail = email.text.trim(),
                                        pass = password.text;
                                    submit(
                                      (a) => signup
                                          ? ref
                                                .read(actionProvider.notifier)
                                                .register(
                                                  a,
                                                  mail,
                                                  pass,
                                                  name.text.trim(),
                                                  desired,
                                                )
                                          : a.login(mail, pass),
                                    );
                                  }
                                }, busy: busy),

                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      signup
                                          ? 'Zaten hesabın var mı?'
                                          : 'Hesabın yok mu?',
                                    ),
                                    TextButton(
                                      onPressed: busy
                                          ? null
                                          : () => context.go(
                                              signup ? '/login' : '/register',
                                            ),
                                      child: Text(
                                        signup ? 'Giriş yap' : 'Kayıt ol',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCards extends StatelessWidget {
  final String current;
  final ValueChanged<String>? change;
  const _RoleCards(this.current, this.change);
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, bounds) {
      final vertical =
          bounds.maxWidth < 310 ||
          MediaQuery.textScalerOf(context).scale(14) > 15;
      return Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final r in [
            ('couple', 'Çift', Icons.favorite_border),
            ('organizer', 'Organizatör', Icons.assignment_outlined),
            ('vendor', 'Tedarikçi', Icons.storefront_outlined),
          ])
            Semantics(
              selected: current == r.$1,
              button: true,
              child: SizedBox(
                width: vertical ? bounds.maxWidth : (bounds.maxWidth - 15) / 3,
                child: Material(
                  color: current == r.$1 ? AppColors.blush : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.field,
                    side: BorderSide(
                      color: current == r.$1
                          ? AppColors.wine
                          : const Color(0xffcbbab2),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.field,
                    onTap: change == null ? null : () => change!(r.$1),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: vertical ? 12 : 18,
                          ),
                          child: Flex(
                            direction: vertical
                                ? Axis.horizontal
                                : Axis.vertical,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(r.$3, color: AppColors.wine, size: 27),
                              const SizedBox(width: 9, height: 8),
                              Text(
                                r.$2,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (current == r.$1)
                          const Positioned(
                            right: 6,
                            top: 6,
                            child: Icon(
                              Icons.check_circle,
                              color: AppColors.wine,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

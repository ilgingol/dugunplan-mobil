import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/coast.dart';
import '../../../core/theme.dart';
import '../domain/account_rules.dart';
import '../domain/auth_repository.dart';
import 'account_controller.dart';
import 'login_view_model.dart';
import 'texts.dart';
import 'widgets/account_widgets.dart';
import 'widgets/motion.dart';

/// S01 Giriş (P-3.8).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const _total = 1400.0;
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final LoginViewModel _vm = LoginViewModel(
    ref.read(accountControllerProvider),
  );
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;
  bool _started = false;

  Animation<double> _part(double begin, double end) => CurvedAnimation(
    parent: _motion,
    curve: Interval(begin / _total, end / _total),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // S01 her oluşturulduğunda bir kez; animasyon azaltmada hiç oynamaz.
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 1;
    } else {
      afterFirstFrames().then((_) {
        if (mounted) _motion.forward();
      });
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    _vm.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_vm.busy) return;
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    final clear = await _vm.signIn(_email.text, _password.text);
    if (clear && mounted) {
      _password.clear();
      setState(() => _submitted = false);
    }
  }

  Future<void> _forgot() => showDialog<void>(
    context: context,
    builder: (_) => ForgotPasswordDialog(
      account: ref.read(accountControllerProvider),
      initialEmail: _email.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final art = (MediaQuery.sizeOf(context).height * .18).clamp(110.0, 170.0);
    final sunrise = _part(0, 1100);
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => AccountScaffold(
        animate: false,
        children: [
          ExcludeSemantics(
            child: Center(
              child: SizedBox(
                width: art,
                height: art * 300 / 260,
                child: AnimatedBuilder(
                  animation: sunrise,
                  builder: (context, _) =>
                      CustomPaint(painter: Coast(sunrise: sunrise.value)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Rise(
            animation: _part(550, 1150),
            distance: 8,
            child: Semantics(
              header: true,
              child: const Text(
                'DüğünPlan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 28,
                  color: Palette.burgundy,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Rise(
            animation: _part(700, 1300),
            distance: 8,
            child: const Text(
              'Hesabına giriş yap',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Palette.muted),
            ),
          ),
          const SizedBox(height: 20),
          Rise(
            animation: _part(800, 1400),
            distance: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _card(),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Hesabın yok mu?',
                      style: TextStyle(fontSize: 14, color: Palette.muted),
                    ),
                    TextButton(
                      onPressed: _vm.busy ? null : () => context.push('/kayit'),
                      child: const Text('Hesap oluştur'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card() => Form(
    key: _form,
    autovalidateMode: _submitted
        ? AutovalidateMode.always
        : AutovalidateMode.disabled,
    child: AutofillGroup(
      child: FormCard(
        children: [
          if (_vm.error != null) ...[
            ErrorBox(_vm.error!),
            const SizedBox(height: 12),
          ],
          AccountField(
            label: 'E-posta',
            controller: _email,
            icon: Icons.mail_outline,
            validator: emailError,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => _vm.clearMessage(),
          ),
          const SizedBox(height: 12),
          AccountField(
            label: 'Şifre',
            controller: _password,
            icon: Icons.lock_outline,
            validator: loginPasswordError,
            password: true,
            action: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: (_) => _vm.clearMessage(),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _vm.busy ? null : _forgot,
              child: const Text('Şifremi unuttum'),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Giriş yap',
            busyLabel: 'Giriş yapılıyor',
            busy: _vm.busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
  );
}

/// "Şifremi unuttum" iletişim kutusu (P-3.8). Sonuç ne olursa olsun aynı
/// metni gösterir; adresin kayıtlı olup olmadığı belli edilmez.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({
    super.key,
    required this.account,
    required this.initialEmail,
  });

  final AccountController account;
  final String initialEmail;

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _submitted = false;
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.account.sendPasswordReset(_email.text);
    } on AuthException catch (e) {
      if (e.failure == AuthFailure.network ||
          e.failure == AuthFailure.tooManyRequests) {
        error = authMessage(e.failure);
      }
    } catch (_) {
      // Diğer sonuçlar da ortak metni gösterir.
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Şifreni yenile'),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        autovalidateMode: _submitted
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _sent
              ? [const InfoNote(AccountTexts.resetSent)]
              : [
                  if (_error != null) ...[
                    ErrorBox(_error!),
                    const SizedBox(height: 12),
                  ],
                  AccountField(
                    label: 'E-posta',
                    controller: _email,
                    icon: Icons.mail_outline,
                    validator: emailError,
                    keyboardType: TextInputType.emailAddress,
                    action: TextInputAction.done,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _send(),
                  ),
                ],
        ),
      ),
    ),
    actions: _sent
        ? [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tamam'),
            ),
          ]
        : [
            TextButton(
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: _busy ? null : _send,
              child: _busy
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Palette.burgundy.withValues(alpha: .5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Gönderiliyor'),
                      ],
                    )
                  : const Text('Bağlantı gönder'),
            ),
          ],
  );
}

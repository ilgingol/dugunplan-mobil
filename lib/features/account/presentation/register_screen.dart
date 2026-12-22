import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../domain/account_rules.dart';
import 'account_controller.dart';
import 'register_view_model.dart';
import 'texts.dart';
import 'widgets/account_widgets.dart';
import 'widgets/role_widgets.dart';

/// S02 Kayıt (P-3.9).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  late final RegisterViewModel _vm = RegisterViewModel(
    ref.read(accountControllerProvider),
  );
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  RoleChoice _role = RoleChoice.couple;
  bool _submitted = false;

  @override
  void dispose() {
    _vm.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_vm.busy) return;
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    await _vm.register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      requestedRole: _role.requested,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => AccountScaffold(
      title: 'Hesap oluştur',
      showBack: true,
      children: [
        Form(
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
                  label: 'Ad',
                  controller: _name,
                  icon: Icons.person_outline,
                  validator: nameError,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) => _vm.clearMessage(),
                ),
                const SizedBox(height: 12),
                AccountField(
                  label: 'E-posta',
                  controller: _email,
                  icon: Icons.mail_outline,
                  validator: emailError,
                  errorText: _vm.emailError,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => _vm.clearEmail(),
                ),
                const SizedBox(height: 12),
                AccountField(
                  label: 'Şifre',
                  controller: _password,
                  icon: Icons.lock_outline,
                  validator: newPasswordError,
                  errorText: _vm.passwordError,
                  helper: AccountTexts.passwordHint,
                  password: true,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _vm.clearPassword(),
                ),
                const SizedBox(height: 12),
                AccountField(
                  label: 'Şifre tekrarı',
                  controller: _repeat,
                  icon: Icons.lock_outline,
                  validator: (value) =>
                      repeatPasswordError(value, _password.text),
                  password: true,
                  action: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _vm.clearMessage(),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        RoleOptions(
          value: _role,
          enabled: !_vm.busy,
          onChanged: (choice) => setState(() => _role = choice),
        ),
        const SizedBox(height: 8),
        const Text(
          AccountTexts.roleNote,
          style: TextStyle(fontSize: 14, color: Palette.muted),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Hesap oluştur',
          busyLabel: 'Hesap oluşturuluyor',
          busy: _vm.busy,
          onPressed: _submit,
        ),
      ],
    ),
  );
}

/// /durum yolunda profil tamamlama hali (P-3.9).
class ProfileCompletionView extends ConsumerStatefulWidget {
  const ProfileCompletionView({super.key});

  @override
  ConsumerState<ProfileCompletionView> createState() =>
      _ProfileCompletionViewState();
}

class _ProfileCompletionViewState extends ConsumerState<ProfileCompletionView> {
  late final AccountController _account = ref.read(accountControllerProvider);
  late final ProfileCompletionViewModel _vm = ProfileCompletionViewModel(
    _account,
  );
  late final _name = TextEditingController(
    text: ref.read(sessionProvider).state.user?.displayName ?? '',
  );
  final _form = GlobalKey<FormState>();
  RoleChoice _role = RoleChoice.couple;
  bool _submitted = false;

  @override
  void dispose() {
    _vm.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_vm.busy) return;
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    await _vm.create(_name.text, _role.requested);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => AccountScaffold(
      title: 'Profilini tamamla',
      children: [
        const Text(
          'Hesabını kullanmak için profilini tamamla.',
          style: TextStyle(fontSize: 14, color: Palette.muted),
        ),
        const SizedBox(height: 12),
        Form(
          key: _form,
          autovalidateMode: _submitted
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: FormCard(
            children: [
              if (_vm.error != null) ...[
                ErrorBox(_vm.error!),
                const SizedBox(height: 12),
              ],
              if (_vm.note != null) ...[
                InfoNote(_vm.note!),
                const SizedBox(height: 12),
              ],
              AccountField(
                label: 'Ad',
                controller: _name,
                icon: Icons.person_outline,
                validator: nameError,
                action: TextInputAction.done,
                autofillHints: const [AutofillHints.name],
                onChanged: (_) => _vm.clearMessage(),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        RoleOptions(
          value: _role,
          enabled: !_vm.busy,
          onChanged: (choice) => setState(() => _role = choice),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Profili oluştur',
          busyLabel: 'Oluşturuluyor',
          busy: _vm.busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: _vm.busy ? null : _account.signOut,
            child: const Text('Çıkış yap'),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../domain/account_rules.dart';
import '../domain/app_user.dart';
import 'account_controller.dart';
import 'profile_view_model.dart';
import 'texts.dart';
import 'widgets/account_widgets.dart';
import 'widgets/role_widgets.dart';

/// S04 Profil (P-3.11).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final SessionController _session = ref.read(sessionProvider);
  late final AccountController _account = ref.read(accountControllerProvider);
  late final ProfileViewModel _vm = ProfileViewModel(_account);
  late final _name = TextEditingController(
    text: _session.state.profile?.displayName ?? '',
  );

  @override
  void dispose() {
    _vm.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_session, _vm, _name]),
    builder: (context, _) {
      final state = _session.state;
      final shown = state.shown;
      final current = state.profile;
      if (shown == null || current == null) return const SizedBox.shrink();
      final typed = _name.text.trim();
      final canSave =
          !_vm.busy &&
          typed != current.displayName &&
          nameError(_name.text) == null;
      return AccountScaffold(
        title: 'Profil',
        // P-4.6: çift ve organizatör S04'e başlangıç sayfasından gelir.
        showBack:
            shown.role == UserRole.couple || shown.role == UserRole.organizer,
        children: [
          const SizedBox(height: 8),
          InitialsAvatar(shown.displayName),
          const SizedBox(height: 8),
          Text(
            shown.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Palette.ink,
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: RoleChip(
              roleLabel(shown.role),
              semanticsLabel: 'Rol: ${roleLabel(shown.role)}',
            ),
          ),
          const SizedBox(height: 16),
          FormCard(
            children: [
              AccountField(
                label: 'Ad',
                controller: _name,
                icon: Icons.person_outline,
                validator: nameError,
                action: TextInputAction.done,
                autofillHints: const [AutofillHints.name],
                onChanged: (_) => _vm.clearMessage(),
                onSubmitted: (_) {
                  if (canSave) _vm.save(_name.text);
                },
              ),
              if (state.hasPendingWrites) ...[
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: RoleChip(AccountTexts.pending, icon: Icons.schedule),
                ),
              ],
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Kaydet',
                busyLabel: 'Kaydediliyor',
                busy: _vm.busy,
                onPressed: canSave ? () => _vm.save(_name.text) : null,
              ),
              if (_vm.error != null) ...[
                const SizedBox(height: 12),
                ErrorBox(_vm.error!),
              ],
              if (_vm.note != null) ...[
                const SizedBox(height: 12),
                InfoNote(_vm.note!),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Palette.divider),
              const SizedBox(height: 8),
              const Text(
                'E-posta',
                style: TextStyle(fontSize: 12, color: Palette.muted),
              ),
              Text(
                state.user?.email ?? '',
                style: const TextStyle(fontSize: 14, color: Palette.ink),
              ),
            ],
          ),
          if (shown.requestedRole != null) ...[
            const SizedBox(height: 12),
            InfoNote(
              requestNote(shown.requestedRole!, shown.role),
              live: false,
            ),
          ],
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Çıkış yap',
            onPressed: _vm.busy ? null : _account.signOut,
          ),
        ],
      );
    },
  );
}

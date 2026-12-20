// P-3.5
import '../../../core/widgets/atelier.dart';
import '../../../core/theme/theme.dart';

// P-3.2, P-3.3 — İzlenebilirlik eşleştirmesi (20.12.2026).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/widgets/shared.dart';
import '../../auth/domain/account.dart';
import '../../auth/domain/users.dart';

class RoleField extends StatelessWidget {
  const RoleField(this.onChanged, {super.key});
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: 'couple',
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Talep edilen rol'),
    items: [
      for (final role in roles.entries)
        DropdownMenuItem(value: role.key, child: Text(role.value)),
    ],
    onChanged: (v) {
      if (v != null) onChanged(v);
    },
  );
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(identityProvider).asData?.value;
    if (user == null || !user.verified) return const SizedBox.shrink();
    final state = ref.watch(profileProvider(user.uid));
    final busy = ref.watch(actionProvider).isLoading;
    final error = state.error;
    // P-3.8 — Baş harfler de profil bilgisi sayılır.
    final profile = state.asData?.value;
    final allowed = profile != null && profile.active && profile.id == user.uid;
    return DPScaffold(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Monogram(allowed ? profile.displayName : '', radius: 38),
          ),
          const SizedBox(height: 12),
          Text(
            'Profilim',
            style: AppTypography.serif(25),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (state.hasError) ...[
            Text(
              error is AccountFailure ? error.message : 'Profil yüklenemedi.',
            ),
            TextButton(
              onPressed: () => ref.invalidate(profileProvider(user.uid)),
              child: const Text('Tekrar dene'),
            ),
          ] else if (state.isLoading)
            const LinearProgressIndicator()
          else if (profile != null && !allowed)
            const Text('Bu hesaba erişim kapalı.')
          else
            _ProfileEditor(
              user,
              state.value,
              key: ValueKey((
                user.uid,
                state.value?.role,
                state.value?.displayName,
              )),
            ),
          // P-4.4
          if (allowed &&
              (profile.role == 'couple' || profile.role == 'organizer')) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () => context.push(
                      profile.role == 'couple' ? '/home' : '/organizer',
                    ),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                profile.role == 'couple' ? 'Düğünlerim' : 'Atanan düğünler',
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    final ok = await ref
                        .read(actionProvider.notifier)
                        .run((a) => a.logout());
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Çıkış yapılamadı.')),
                      );
                    }
                  },
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
  }
}

class _ProfileEditor extends ConsumerStatefulWidget {
  const _ProfileEditor(this.user, this.profile, {super.key});
  final Identity user;
  final UserProfile? profile;
  @override
  ConsumerState<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<_ProfileEditor> {
  late final name = TextEditingController(text: widget.profile?.displayName);
  final form = GlobalKey<FormState>();
  String desired = 'couple';
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.user.email,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              if (profile == null)
                const Text(
                  'Hesabın hazır. Devam etmek için eksik profilini tamamla.',
                )
              else ...[
                Text(
                  'Rolün: ${roles[profile.role] ?? "Yönetici"}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (profile.role == 'couple' && profile.desiredRole != 'couple')
                  Text(
                    '${roles[profile.desiredRole]} yetkisi yönetici onayı gerektirir.',
                  ),
              ],
              const SizedBox(height: 16),
              DPTextField('Ad soyad', name, validateName),
              if (profile == null) ...[
                const SizedBox(height: 12),
                RoleField((v) => desired = v),
              ],
              const SizedBox(height: 16),
              DPButton(
                profile == null ? 'Profili tamamla' : 'Adı kaydet',
                () async {
                  if (!form.currentState!.validate()) return;
                  final messenger = ScaffoldMessenger.of(context);
                  final container = ProviderScope.containerOf(
                    context,
                    listen: false,
                  );
                  final owner = widget.user;
                  final ok = await ref
                      .read(actionProvider.notifier)
                      .save(
                        widget.user,
                        name.text.trim(),
                        desired,
                        missing: profile == null,
                      );
                  if (messenger.mounted &&
                      container.read(identityProvider).asData?.value == owner) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          ok ? 'Profil kaydedildi.' : 'Profil kaydedilemedi. Bağlantını ve erişim iznini kontrol et.',
                        ),
                      ),
                    );
                  }
                },
                busy: ref.watch(actionProvider).isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

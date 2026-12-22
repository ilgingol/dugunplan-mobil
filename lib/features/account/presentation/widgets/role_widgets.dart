import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../domain/account_rules.dart';
import '../../domain/app_user.dart';
import 'motion.dart';

/// Kayıttaki rol talebi seçenekleri (P-3.9).
enum RoleChoice { couple, organizer, vendor }

extension RoleChoiceX on RoleChoice {
  String get label => switch (this) {
    RoleChoice.couple => 'Yalnız çift olarak kullanacağım',
    RoleChoice.organizer => 'Organizatör olmak istiyorum',
    RoleChoice.vendor => 'Tedarikçi olmak istiyorum',
  };

  IconData get icon => switch (this) {
    RoleChoice.couple => Icons.favorite_border,
    RoleChoice.organizer => Icons.assignment_outlined,
    RoleChoice.vendor => Icons.storefront_outlined,
  };

  /// "Yalnız çift" talep değildir.
  RequestedRole? get requested => switch (this) {
    RoleChoice.couple => null,
    RoleChoice.organizer => RequestedRole.organizer,
    RoleChoice.vendor => RequestedRole.vendor,
  };
}

/// "Rol talebi" başlığı ve üç seçenek; tek seçimli radyo grubu (P-3.7).
class RoleOptions extends StatelessWidget {
  const RoleOptions({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final RoleChoice value;
  final ValueChanged<RoleChoice> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: const Text(
          'Rol talebi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Palette.ink,
          ),
        ),
      ),
      const SizedBox(height: 8),
      RadioGroup<RoleChoice>(
        groupValue: value,
        onChanged: (choice) {
          if (enabled && choice != null) onChanged(choice);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final choice in RoleChoice.values) ...[
              if (choice != RoleChoice.couple) const SizedBox(height: 6),
              _RoleRow(
                choice: choice,
                selected: choice == value,
                onTap: enabled ? () => onChanged(choice) : null,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final RoleChoice choice;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Material(
      color: selected ? Palette.selectedBox : Palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? Palette.burgundy : Palette.cardLine,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(choice.icon, size: 20, color: Palette.gold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    choice.label,
                    style: const TextStyle(fontSize: 14, color: Palette.ink),
                  ),
                ),
                Radio<RoleChoice>(value: choice, enabled: onTap != null),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// 72 dp baş harf dairesi; süstür (P-3.7).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: PopIn(
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Palette.burgundy,
            shape: BoxShape.circle,
          ),
          child: Text(
            initialsOf(name),
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 26,
              color: Palette.ivory,
            ),
          ),
        ),
      ),
    ),
  );
}

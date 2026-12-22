import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import 'motion.dart';

/// P-3.6 ortak düzen: kaydırılabilir, üstten başlayan, en çok 480 dp sütun.
class AccountScaffold extends StatelessWidget {
  const AccountScaffold({
    super.key,
    this.title,
    this.showBack = false,
    this.animate = true,
    required this.children,
  });

  final String? title;
  final bool showBack;
  final bool animate;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(title: Text(title!), automaticallyImplyLeading: showBack),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: animate ? EntranceFade(child: column) : column,
            ),
          ),
        ),
      ),
    );
  }
}

/// Beyaz form kartı (P-3.7).
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Palette.cardLine),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// Kutunun dışında kalıcı etiketli alan (P-3.6).
class AccountField extends StatefulWidget {
  const AccountField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.validator,
    this.password = false,
    this.helper,
    this.errorText,
    this.keyboardType,
    this.action = TextInputAction.next,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final bool password;
  final String? helper;

  /// Sunucudan gelen alan hatası (ör. kayıtta invalidEmail).
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction action;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AccountField> createState() => _AccountFieldState();
}

class _AccountFieldState extends State<AccountField> {
  bool _hidden = true;

  /// Göster/gizle düğmesi dokunarak kullanılır; klavyenin "sonraki" eylemi
  /// onu atlayıp bir sonraki alana geçer.
  final _toggleFocus = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _toggleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: Text(
          widget.label,
          style: const TextStyle(fontSize: 12, color: Palette.burgundy),
        ),
      ),
      const SizedBox(height: 4),
      Semantics(
        label: widget.label,
        child: TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          obscureText: widget.password && _hidden,
          enableSuggestions: !widget.password,
          autocorrect: !widget.password,
          keyboardType: widget.keyboardType,
          textInputAction: widget.action,
          autofillHints: widget.autofillHints,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          style: const TextStyle(fontSize: 14, color: Palette.ink),
          decoration: InputDecoration(
            constraints: const BoxConstraints(minHeight: 48),
            prefixIcon: ExcludeSemantics(child: Icon(widget.icon, size: 20)),
            helperText: widget.helper,
            errorText: widget.errorText,
            suffixIcon: widget.password
                ? IconButton(
                    focusNode: _toggleFocus,
                    tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ),
    ],
  );
}

Widget _busyChild(String label, String busyLabel, bool busy, Color color) =>
    busy
    ? Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(busyLabel)),
        ],
      )
    : Text(label, textAlign: TextAlign.center);

/// Birincil düğme; işlem sürerken göstergeli ve %85 opak (P-3.6, P-3.7).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel = '',
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: busy
        ? FilledButton.styleFrom(
            disabledBackgroundColor: Palette.burgundy.withValues(alpha: .85),
            disabledForegroundColor: Colors.white,
          )
        : null,
    child: _busyChild(label, busyLabel, busy, Colors.white),
  );
}

/// Çerçeveli düğme; işlem sürerken göstergeli.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel = '',
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: busy ? null : onPressed,
    child: _busyChild(
      label,
      busyLabel,
      busy,
      Palette.burgundy.withValues(alpha: .5),
    ),
  );
}

/// İşlem hatası kutusu; ekran okuyucuya duyurulur.
class ErrorBox extends StatelessWidget {
  const ErrorBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.errorBox,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: 18,
                color: Palette.errorText,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, color: Palette.errorText),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Bilgi ve başarı notu; ekran okuyucuya duyurulur.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.live = true});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: live,
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.noteBox,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, color: Palette.noteText),
        ),
      ),
    ),
  );
}

/// 64 dp durum simgesi; süstür (P-3.7).
class StatusIcon extends StatelessWidget {
  const StatusIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: PopIn(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Palette.card,
            shape: BoxShape.circle,
            border: Border.all(color: Palette.gold, width: 1.5),
          ),
          child: Icon(icon, size: 28, color: Palette.burgundy),
        ),
      ),
    ),
  );
}

/// Rol etiketi; isteğe bağlı simgeli.
class RoleChip extends StatelessWidget {
  const RoleChip(this.text, {super.key, this.icon, this.semanticsLabel});

  final String text;
  final IconData? icon;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    excludeSemantics: semanticsLabel != null,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.chipBox,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              ExcludeSemantics(
                child: Icon(icon, size: 14, color: Palette.noteText),
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                text,
                style: const TextStyle(fontSize: 12, color: Palette.noteText),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

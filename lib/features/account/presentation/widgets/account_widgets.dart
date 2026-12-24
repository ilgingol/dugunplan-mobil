import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme.dart';
import 'motion.dart';

/// P-3.6 ortak düzen: kaydırılabilir, üstten başlayan, en çok 480 dp sütun.
class AccountScaffold extends StatelessWidget {
  const AccountScaffold({
    super.key,
    this.title,
    this.showBack = false,
    this.animate = true,
    this.actions,
    this.floatingActionButton,
    required this.children,
  });

  final String? title;
  final bool showBack;
  final bool animate;

  /// Başlık çubuğunun sağındaki öğeler (P-4.7).
  final List<Widget>? actions;

  /// Yüzen düğme (P-6.5); verilmezse görünüm aynıdır.
  final Widget? floatingActionButton;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return Scaffold(
      floatingActionButton: floatingActionButton,
      // Düğmenin belirmesi sayfanın kendi hareketidir (P-6.5); Scaffold'un
      // ölçek ve dönme geçişi kullanılmaz, animasyon azaltmada da oynamaz.
      floatingActionButtonAnimator: floatingActionButton == null
          ? null
          : FloatingActionButtonAnimator.noAnimation,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              automaticallyImplyLeading: showBack,
              actions: actions,
            ),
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
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.maxLength,
    this.hintText,
    this.suffixText,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.monospace = false,
    this.maxLines = 1,
    this.showCounter = false,
    this.style,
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

  // P-4.7 isteğe bağlı parametreler; varsayılanlar P03 davranışını korur.
  final bool readOnly;
  final GestureTapCallback? onTap;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;

  /// Verilirse sayaç gizlidir.
  final int? maxLength;
  final String? hintText;
  final String? suffixText;
  final bool autocorrect;
  final bool enableSuggestions;

  /// Kod alanı: monospace 15 sp, harf aralığı 1.
  final bool monospace;

  // P-6.5 isteğe bağlı parametreler; varsayılanlar önceki davranışı korur.
  /// 1'den büyükse klavye çok satırlıdır ve eylem yeni satırdır.
  final int maxLines;

  /// true ise maxLength sayacı "{n}/{max}" görünür.
  final bool showCounter;

  /// P-6.12: verilirse girilen metnin biçimi; verilmezse görünüm aynıdır.
  final TextStyle? style;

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
          enableSuggestions: !widget.password && widget.enableSuggestions,
          autocorrect: !widget.password && widget.autocorrect,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          focusNode: widget.focusNode,
          textCapitalization: widget.textCapitalization,
          inputFormatters: widget.inputFormatters,
          maxLength: widget.maxLength,
          maxLines: widget.maxLines,
          minLines: 1,
          keyboardType: widget.maxLines > 1
              ? TextInputType.multiline
              : widget.keyboardType,
          textInputAction: widget.maxLines > 1
              ? TextInputAction.newline
              : widget.action,
          autofillHints: widget.autofillHints,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          style:
              widget.style ??
              (widget.monospace
                  ? const TextStyle(
                      fontSize: 15,
                      fontFamily: 'monospace',
                      letterSpacing: 1,
                      color: Palette.ink,
                    )
                  : const TextStyle(fontSize: 14, color: Palette.ink)),
          decoration: InputDecoration(
            constraints: const BoxConstraints(minHeight: 48),
            hintText: widget.hintText,
            suffixText: widget.suffixText,
            counterText: widget.maxLength == null || widget.showCounter
                ? null
                : '',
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

Widget _busyChild(
  String label,
  String busyLabel,
  bool busy,
  Color color, [
  IconData? icon,
]) => busy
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
    : icon == null
    ? Text(label, textAlign: TextAlign.center)
    : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      );

/// Birincil düğme; işlem sürerken göstergeli ve %85 opak (P-3.6, P-3.7).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel = '',
    this.icon,
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback? onPressed;

  /// Metnin solunda 18 dp simge (P-4.7).
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: busy
        ? FilledButton.styleFrom(
            disabledBackgroundColor: Palette.burgundy.withValues(alpha: .85),
            disabledForegroundColor: Colors.white,
          )
        : null,
    child: _busyChild(label, busyLabel, busy, Colors.white, icon),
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
    this.icon,
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback? onPressed;

  /// Metnin solunda 18 dp simge (P-4.7).
  final IconData? icon;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: busy ? null : onPressed,
    child: _busyChild(
      label,
      busyLabel,
      busy,
      Palette.burgundy.withValues(alpha: .5),
      icon,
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
  const InfoNote(this.text, {super.key, this.live = true, this.icon});

  final String text;
  final bool live;

  /// Solda 18 dp, metin renginde simge (P-4.7).
  final IconData? icon;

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
        child: icon == null
            ? Text(
                text,
                style: const TextStyle(fontSize: 14, color: Palette.noteText),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(icon, size: 18, color: Palette.noteText),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Palette.noteText,
                      ),
                    ),
                  ),
                ],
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

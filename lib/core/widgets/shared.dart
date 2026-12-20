// P-1.1 — İzlenebilirlik eşleştirmesi (20.12.2026).
// P-1.4
import 'atelier.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DPScaffold extends StatelessWidget {
  // P-4.6
  const DPScaffold(this.child, {super.key, this.alignment = Alignment.center});
  final Alignment alignment;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Align(
        alignment: alignment,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class DPButton extends StatelessWidget {
  const DPButton(this.label, this.action, {super.key, this.busy = false});
  final String label;
  final VoidCallback? action;
  final bool busy;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : action,
    child: Text(busy ? 'Bekleyin…' : label),
  );
}

// P-3.6
class DPTextField extends StatefulWidget {
  const DPTextField(
    this.label,
    this.controller,
    this.validate, {
    super.key,
    this.secret = false,
    this.email = false,
    this.icon,
  });
  final String label;
  final TextEditingController controller;
  final String? Function(String?) validate;
  final bool secret, email;
  final IconData? icon;
  @override
  State<DPTextField> createState() => _FieldState();
}

class _FieldState extends State<DPTextField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: widget.validate,
    obscureText: widget.secret && hidden,
    autocorrect: false,
    enableSuggestions: !widget.secret,
    keyboardType: widget.email
        ? TextInputType.emailAddress
        : TextInputType.text,
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: widget.secret
          ? IconButton(
              tooltip: hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
              icon: Icon(
                hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 21,
              ),
              onPressed: () => setState(() => hidden = !hidden),
            )
          : null,
      prefixIcon: Icon(
        widget.secret
            ? Icons.lock_outline
            : widget.email
            ? Icons.mail_outline
            : widget.icon ?? Icons.person_outline,
        size: 21,
      ),
    ),
  );
}

class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView(
    this.value,
    this.content,
    this.retry, {
    super.key,
    required this.empty,
    required this.isEmpty,
  });
  final AsyncValue<T> value;
  final Widget Function(T) content;
  final bool Function(T) isEmpty;
  final Widget empty;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => value.when(
    loading: () => const Scaffold(body: Center(child: BrandMark())),
    // P-1.7
    error: (e, _) => DPScaffold(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(),
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: Text(
              e == 'permissionDenied'
                  ? 'Erişim reddedildi.'
                  : 'Oturum bilgilerine ulaşılamadı.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bağlantını kontrol edip tekrar dene.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          DPButton('Tekrar dene', retry),
        ],
      ),
    ),
    data: (v) => isEmpty(v) ? empty : content(v),
  );
}

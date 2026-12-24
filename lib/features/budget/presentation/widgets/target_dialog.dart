import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../domain/budget_rules.dart';
import '../budget_texts.dart';
import '../budget_view_model.dart';

/// Hedef kutusunu açar (P-6.7). [save] setTarget'ı çağırır.
Future<void> showTargetDialog(
  BuildContext context, {
  required int? current,
  required Future<void> Function(int kurus) save,
  Duration ackTimeout = const Duration(seconds: 10),
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) =>
      TargetDialog(current: current, save: save, ackTimeout: ackTimeout),
);

class TargetDialog extends StatefulWidget {
  const TargetDialog({
    super.key,
    required this.current,
    required this.save,
    this.ackTimeout = const Duration(seconds: 10),
  });

  final int? current;
  final Future<void> Function(int kurus) save;
  final Duration ackTimeout;

  @override
  State<TargetDialog> createState() => _TargetDialogState();
}

class _TargetDialogState extends State<TargetDialog> {
  late final WriteViewModel _vm = WriteViewModel(ackTimeout: widget.ackTimeout);
  late final TextEditingController _amount = TextEditingController(
    text: widget.current == null ? '' : moneyInput(widget.current!),
  );
  bool _submitted = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVm);
  }

  void _onVm() {
    if (_vm.done && !_closed && mounted) {
      _closed = true;
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onVm);
    _vm.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (_vm.busy) return;
    setState(() => _submitted = true);
    final input = parseMoney(_amount.text);
    final kurus = input.kurus;
    if (kurus == null) return;
    _vm.run(() => widget.save(kurus));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final busy = _vm.busy;
      final error = parseMoney(_amount.text).error;
      return PopScope(
        canPop: !busy,
        child: AlertDialog(
          title: const Text(BudgetTexts.targetTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_vm.error != null) ...[
                  ErrorBox(_vm.error!),
                  const SizedBox(height: 12),
                ],
                AccountField(
                  label: BudgetTexts.targetLabel,
                  controller: _amount,
                  icon: Icons.track_changes,
                  suffixText: '₺',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  action: TextInputAction.done,
                  errorText: _submitted && error != null
                      ? moneyErrorText(error)
                      : null,
                  onChanged: (_) {
                    _vm.clearError();
                    setState(() {});
                  },
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 6),
                const Text(
                  BudgetTexts.targetHelp,
                  style: TextStyle(fontSize: 12, color: Palette.muted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: const Text(BudgetTexts.cancel),
            ),
            TextButton(
              onPressed: busy ? null : _save,
              child: Text(busy ? BudgetTexts.saving : BudgetTexts.save),
            ),
          ],
        ),
      );
    },
  );
}

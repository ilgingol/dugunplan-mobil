import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../account/presentation/texts.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../account/presentation/widgets/motion.dart';
import '../plan_texts.dart';

const _serif = 'serif';

/// S07'nin giriş denetleyicisi ve çubukların başlama izni (P-5.6).
class PlanMotion extends InheritedWidget {
  const PlanMotion({
    super.key,
    required this.entrance,
    required this.bars,
    required this.still,
    required super.child,
  });

  /// 600 ms'lik giriş: k. yerdeki öğe k × 60 ms'de başlar, 300 ms sürer.
  final Animation<double> entrance;

  /// Girişle aynı karede başlayan 650 ms'lik çubuk saati. Başlangıçta
  /// görünen çubuklar bu saatin 250–650 ms aralığında dolar.
  final Animation<double> bars;

  /// Animasyon azaltma açık.
  final bool still;

  static PlanMotion? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlanMotion>();

  @override
  bool updateShouldNotify(PlanMotion oldWidget) =>
      entrance != oldWidget.entrance ||
      bars != oldWidget.bars ||
      still != oldWidget.still;
}

/// Sabit yerli giriş öğesi: opaklık 0 → 1 ve 8 dp aşağıdan (P-5.6).
class EntrySlot extends StatelessWidget {
  const EntrySlot({super.key, required this.slot, required this.child});

  /// 0 büyük kart, 1 not, 2–5 bölüm kartları.
  final int slot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = PlanMotion.of(context);
    if (motion == null) return child;
    return Rise(
      animation: motion.entrance,
      distance: 8,
      curve: Interval(
        slot * 60 / 600,
        (slot * 60 + 300) / 600,
        curve: Curves.easeOut,
      ),
      child: child,
    );
  }
}

/// İlk görünüşte 0'dan 400 ms'de dolan değer; sonraki değişiklikler
/// animasyonsuzdur (P-5.6). Halka grafik de kullanır (P-6.5).
class GrowOnce extends StatefulWidget {
  const GrowOnce({super.key, required this.builder});

  final Widget Function(BuildContext context, double grow) builder;

  @override
  State<GrowOnce> createState() => _GrowOnceState();
}

class _GrowOnceState extends State<GrowOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _own = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  Animation<double>? _grow;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_grow != null) return;
    final motion = PlanMotion.of(context);
    if (motion == null || motion.still) {
      _own.value = 1;
      _grow = _own;
    } else if (motion.bars.value * 650 < 250) {
      // Başlangıçtan 250 ms geçmeden görünen çubuk 250 ms'de başlar ve
      // 650 ms'de biter; girişle aynı saati kullandığı için kare kaymaz.
      _grow = CurvedAnimation(
        parent: motion.bars,
        curve: const Interval(250 / 650, 1, curve: Curves.easeOut),
      );
    } else {
      _grow = CurvedAnimation(parent: _own, curve: Curves.easeOut);
      _own.forward();
    }
  }

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _grow!,
    builder: (context, _) => widget.builder(context, _grow!.value),
  );
}

/// 8 dp çubuk; süstür (P-5.6).
class PlanBar extends StatelessWidget {
  const PlanBar({super.key, required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.skeleton,
          borderRadius: BorderRadius.circular(4),
        ),
        child: GrowOnce(
          builder: (context, grow) => Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (fraction.clamp(0.0, 1.0)) * grow,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Yığılmış çubuk; parçalar sayılarla orantılı ve aralıksızdır. Sayısı 0
/// olan parça gösterilmez. Süstür (P-5.6).
class StackedBar extends StatelessWidget {
  const StackedBar({super.key, required this.parts});

  final List<(int, Color)> parts;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in parts)
        if (p.$1 > 0) p,
    ];
    return ExcludeSemantics(
      child: SizedBox(
        height: 8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Palette.skeleton,
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: GrowOnce(
              builder: (context, grow) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: grow,
                  heightFactor: 1,
                  // P-5.13: parçalar çubuğun 8 dp yüksekliğini doldurur.
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in shown)
                        Expanded(
                          flex: p.$1,
                          child: ColoredBox(color: p.$2),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 8×8 dp renk kutucuğu ve metin (P-5.6).
class LegendItem extends StatelessWidget {
  const LegendItem({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, color: Palette.ink),
        ),
      ),
    ],
  );
}

/// Büyük sayı ve aynı taban çizgisindeki ikincil metin (P-5.6).
class BigNumber extends StatelessWidget {
  const BigNumber({
    super.key,
    required this.value,
    required this.suffix,
    this.alert = false,
  });

  final String value;
  final String suffix;
  final bool alert;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: _serif,
            fontSize: 22,
            color: alert ? Palette.error : Palette.ink,
          ),
        ),
        TextSpan(
          text: ' $suffix',
          style: const TextStyle(fontSize: 13, color: Palette.muted),
        ),
      ],
    ),
  );
}

/// "Yakında" etiketi (P-5.6).
class SoonChip extends StatelessWidget {
  const SoonChip({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.soonBox,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Text(
        PlanTexts.soon,
        style: TextStyle(fontSize: 12, color: Palette.muted),
      ),
    ),
  );
}

/// İçerik genişliğinde, simgeli çerçeveli düğme (P-5.6).
class FirstStepButton extends StatelessWidget {
  const FirstStepButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.outlinedButtonTheme.style ?? const ButtonStyle();
    return Align(
      alignment: Alignment.centerLeft,
      child: Theme(
        data: theme.copyWith(
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: style.copyWith(
              minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
            ),
          ),
        ),
        child: SecondaryButton(label: label, icon: icon, onPressed: onPressed),
      ),
    );
  }
}

enum PlanAccent { none, next, late }

/// S07 bölüm kartı (P-5.6).
///
/// [label] verilirse görünen içerik anlamsal ağaçtan çıkarılır ve kart bu
/// etiketle okunur; [action] ayrı düğme olarak kalır. [onTap] verilirse
/// kartın tamamı dokunulabilir ve düğme olarak işaretlenir.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.soon = false,
    this.onTap,
    this.label,
    this.accent = PlanAccent.none,
    this.pending = false,
    this.body,
    this.bodyGap = 6,
    this.action,
  });

  final IconData icon;
  final String title;

  /// Tek satırlı kartta başlığın altındaki metin (Masa düzeni).
  final String? subtitle;
  final bool soon;
  final VoidCallback? onTap;
  final String? label;
  final PlanAccent accent;
  final bool pending;
  final Widget? body;
  final double bodyGap;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final (line, tint, strip) = switch (accent) {
      PlanAccent.none => (Palette.cardLine, null, null),
      PlanAccent.next => (Palette.nextLine, Palette.nextTint, Palette.gold),
      PlanAccent.late => (Palette.lateLine, Palette.lateTint, Palette.error),
    };
    final header = Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: soon ? Palette.softIcon : Palette.fieldIcon,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: subtitle == null
              ? _title()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Palette.muted,
                      ),
                    ),
                  ],
                ),
        ),
        if (soon)
          const SoonChip()
        else if (onTap != null)
          const Icon(Icons.chevron_right, size: 20, color: Palette.softIcon),
      ],
    );
    Widget shown = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (body != null) ...[SizedBox(height: bodyGap), body!],
        if (pending) ...[
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: RoleChip(AccountTexts.pending, icon: Icons.schedule),
          ),
        ],
      ],
    );
    if (label != null) shown = ExcludeSemantics(child: shown);
    final content = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          shown,
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    );
    final radius = BorderRadius.circular(16);
    final decoration = BoxDecoration(
      color: tint == null ? Palette.card : null,
      gradient: tint == null
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tint, Palette.card],
            ),
      borderRadius: radius,
      border: Border.all(color: line),
    );
    Widget inner = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: strip == null
          ? content
          : Stack(
              children: [
                content,
                Positioned(
                  left: 0,
                  top: 12,
                  bottom: 12,
                  width: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: strip,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
    if (onTap != null) {
      inner = InkWell(onTap: onTap, borderRadius: radius, child: inner);
    }
    final card = Material(
      type: MaterialType.transparency,
      child: Ink(decoration: decoration, child: inner),
    );
    if (label == null) return card;
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      child: card,
    );
  }

  Widget _title() => Text(
    title,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Palette.ink,
    ),
  );
}

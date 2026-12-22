import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Ekranın ilk karesi gerçekten çizildikten sonra tamamlanır.
///
/// Yeni ekranın ilk karesi telefonda uzun sürebilir (özellikle hata ayıklama
/// derlemesinde). Animasyon o sırada başlarsa saati ilerler ve ekran doğrudan
/// son hâle atlar. Bu yüzden animasyon ilk karelerden sonra başlatılır.
Future<void> afterFirstFrames() async {
  final binding = SchedulerBinding.instance;
  await binding.endOfFrame;
  await binding.endOfFrame;
  await binding.endOfFrame;
}

/// P-3.7: içerik 300 ms'de opaklık 0 → 1 ile 8 dp aşağıdan gelir.
/// Animasyon azaltma açıkken ilk karede son hâliyle görünür.
class EntranceFade extends StatefulWidget {
  const EntranceFade({super.key, required this.child});

  final Widget child;

  @override
  State<EntranceFade> createState() => _EntranceFadeState();
}

class _EntranceFadeState extends State<EntranceFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      afterFirstFrames().then((_) {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Rise(animation: _controller, distance: 8, child: widget.child);
}

/// Opaklık ve dikey kayma; [animation] 0 → 1.
class Rise extends AnimatedWidget {
  const Rise({
    super.key,
    required Animation<double> animation,
    required this.distance,
    required this.child,
    this.curve = Curves.easeOut,
  }) : super(listenable: animation);

  final double distance;
  final Widget child;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final t = curve.transform((listenable as Animation<double>).value);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, distance * (1 - t)),
        child: child,
      ),
    );
  }
}

/// P-3.7: durum simgesi ve baş harf dairesi 150 ms sonra başlayıp 500 ms'de
/// ölçek 0,6 → 1 ve opaklık 0 → 1 olarak belirir.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child});

  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  static const _start = 150 / 650;
  late final Animation<double> _scale = Tween(begin: .6, end: 1.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(_start, 1, curve: Curves.easeOutBack),
    ),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_start, 1, curve: Curves.easeOut),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      afterFirstFrames().then((_) {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Opacity(
      opacity: _opacity.value.clamp(0.0, 1.0),
      child: Transform.scale(scale: _scale.value, child: child),
    ),
    child: widget.child,
  );
}

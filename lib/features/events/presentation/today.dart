import 'package:flutter/widgets.dart';

/// Uygulama ön plana döndüğünde (AppLifecycleState.resumed) haber verir;
/// S05 ve S21 bugünü yeniden hesaplar (P-4.8).
class ResumeObserver with WidgetsBindingObserver {
  ResumeObserver(this._onResume) {
    WidgetsBinding.instance.addObserver(this);
  }

  final VoidCallback _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }

  void dispose() => WidgetsBinding.instance.removeObserver(this);
}

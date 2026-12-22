import 'dart:async';

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

/// Uygulama genelindeki Firebase durumu; DugunPlanApp'e verilir (P-3.2).
final firebase = FirebaseBootstrap();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DugunPlanApp(bootstrap: firebase));
  unawaited(firebase.start());
}

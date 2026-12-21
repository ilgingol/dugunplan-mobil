import 'dart:async';

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

/// Uygulama genelindeki Firebase durumu. P03'te durum yönetimine taşınacak.
final firebase = FirebaseBootstrap();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DugunPlanApp());
  unawaited(firebase.start());
}

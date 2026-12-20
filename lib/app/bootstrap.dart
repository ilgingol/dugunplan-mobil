import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/auth/data/firebase_account.dart';
import '../features/auth/domain/account.dart';
import '../features/auth/data/firebase_profiles.dart';
import '../features/auth/domain/users.dart';

import '../features/events/domain/events.dart';
import '../features/events/data/firebase_events.dart';

Future<(Account, UserProfileRepository, WeddingEventRepository)>
bootstrap() async {
  final app = await Firebase.initializeApp();
  if (app.options.projectId != 'ssaa-54bd4') {
    throw StateError('Firebase proje kimliği uyuşmuyor.');
  }
  final db = FirebaseFirestore.instance;
  db.settings = const Settings(persistenceEnabled: false);
  final auth = FirebaseAuth.instance;
  if (const bool.fromEnvironment('USE_EMULATOR')) {
    const host = String.fromEnvironment(
      'EMULATOR_HOST',
      defaultValue: '10.0.2.2',
    );
    await auth.useAuthEmulator(host, 9099);
    db.useFirestoreEmulator(host, 8080);
  }
  await auth.setLanguageCode('tr');
  return (
    FirebaseAccount(auth),
    FirebaseProfiles(db),
    FirebaseEvents(db, auth),
  );
}

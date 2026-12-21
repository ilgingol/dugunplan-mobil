import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase bağlantısının uygulama içindeki durumu (P-2.3).
enum FirebaseStatus { starting, ready, failed }

typedef FirebaseInitializer = Future<void> Function();

/// Android, google-services.json dosyasını Gradle eklentisiyle okur.
/// Bu yüzden seçenek verilmez ve firebase_options.dart kullanılmaz.
Future<void> initializeFirebase() async {
  await Firebase.initializeApp();
}

/// Firebase'i açılış ekranını bekletmeden başlatır.
///
/// Bekleyen yazma kararı (P-2.11): Firestore çevrimdışı önbelleği Android
/// varsayılanında açık kalır. Önbellekte bekleyen yazma sunucu onayı sayılmaz.
/// Ekranlar bir kaydı ancak sunucu onayından sonra kaydedildi diye gösterir;
/// bekleyen veya başarısız yazma toplamlara ve sayaçlara eklenmez.
class FirebaseBootstrap extends ValueNotifier<FirebaseStatus> {
  FirebaseBootstrap({this._initializer = initializeFirebase})
    : super(FirebaseStatus.starting);

  final FirebaseInitializer _initializer;
  Future<void>? _start;

  /// Birden çok çağrıda başlatma yalnız bir kez yapılır.
  Future<void> start() => _start ??= _run();

  Future<void> _run() async {
    try {
      await _initializer();
      value = FirebaseStatus.ready;
    } catch (error) {
      // Yalnız hata türü yazılır; proje kimliği veya ayrıntı günlüğe girmez.
      debugPrint('Firebase başlatılamadı: ${error.runtimeType}');
      value = FirebaseStatus.failed;
    }
  }
}

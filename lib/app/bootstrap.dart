import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase bağlantısının uygulama içindeki durumu (P-2.3).
enum FirebaseStatus { starting, ready, failed }

typedef FirebaseInitializer = Future<void> Function();

/// P-3.3: yalnız hata ayıklama derlemesinde ve bu bayrakla emülatörlere
/// bağlanılır. Release derleme her zaman gerçek Firebase'i kullanır.
const _useEmulator = bool.fromEnvironment('DUGUNPLAN_EMULATOR');

/// Android, google-services.json dosyasını Gradle eklentisiyle okur.
/// Bu yüzden seçenek verilmez ve firebase_options.dart kullanılmaz.
///
/// P-3.2: Firebase'e özgü bütün başlangıç işleri burada,
/// initializeApp bittikten sonra yapılır.
Future<void> initializeFirebase() async {
  await Firebase.initializeApp();
  if (kDebugMode && _useEmulator) {
    // Gerçek telefon adb reverse ile 127.0.0.1'e yönlenir; eklentinin
    // Android emülatörü için yaptığı 10.0.2.2 dönüşümü kapatılır.
    await FirebaseAuth.instance.useAuthEmulator(
      '127.0.0.1',
      9099,
      automaticHostMapping: false,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      '127.0.0.1',
      8085,
      automaticHostMapping: false,
    );
  }
  await FirebaseAuth.instance.setLanguageCode('tr');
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

  /// P-3.2: yalnız failed durumunda başlatmayı yeniden dener.
  /// Deneme sürerken durum starting olur.
  Future<void> retry() {
    if (value != FirebaseStatus.failed) return _start ?? Future.value();
    value = FirebaseStatus.starting;
    return _start = _run();
  }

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

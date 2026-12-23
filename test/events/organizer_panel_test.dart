import 'dart:async';

import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/organizer_code.dart';
import 'package:dugunplan/features/events/domain/organizer_code_repository.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/plan/presentation/plan_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

const _network =
    'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.';

OwnCodeSnapshot ownOf(
  List<String> codes, {
  bool cache = false,
  String name = 'Selin Kaya',
}) => OwnCodeSnapshot(
  codes: [
    for (final c in codes) OrganizerCode(code: c, uid: 'u1', displayName: name),
  ],
  isFromCache: cache,
);

typedef Panel = (
  FakeEventRepository,
  FakeOrganizerCodeRepository,
  FakeProfileRepository,
);

Future<Panel> openPanel(
  WidgetTester tester, {
  EventListSnapshot? assigned,
  bool noList = false,
  OwnCodeSnapshot? own,
  bool noCode = false,
  bool settle = true,
  DateTime Function()? now,
  Map<String, EventException> codeErrors = const {},
}) async {
  final events = FakeEventRepository()
    ..assigned = noList ? null : (assigned ?? listOf(const []));
  final codes = FakeOrganizerCodeRepository(own: own ?? ownOf(['7K3Q9XMP']))
    ..errors.addAll(codeErrors);
  if (noCode) codes.own = null;
  final profiles = FakeProfileRepository()
    ..initial = snap(appUser(role: UserRole.organizer, name: 'Selin Kaya'));
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: profiles,
    events: events,
    codes: codes,
    now: now,
    settle: settle,
    size: const Size(412, 1400),
  );
  return (events, codes, profiles);
}

Finder get codeCard => find.ancestor(
  of: find.text('Organizatör kodun'),
  matching: find.byType(FormCard),
);

Finder button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

bool enabled(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(button(label).first).onPressed != null;

void main() {
  final near = wedding(id: 'a', title: 'Ayşe ile Mert', owner: 'c1');
  final far = wedding(
    id: 'b',
    title: 'Elif ile Can',
    dateKey: '2027-09-05',
    city: 'Muğla',
    owner: 'c2',
  );

  group('AC-4.11 liste', () {
    testWidgets('selamlama, özet, kartlar ve kod kartı sırası', (tester) async {
      await openPanel(tester, assigned: listOf([far, near]));
      expect(find.widgetWithText(AppBar, 'Organizatör paneli'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.text('SK'), findsOneWidget);
      final order = [
        find.text('Merhaba, Selin'),
        find.text('2 düğün sana atandı. En yakını 153 gün sonra.'),
        find.byType(EventHeroCard),
        find.byType(EventCard),
        find.text('Organizatör kodun'),
      ];
      final tops = [for (final f in order) tester.getTopLeft(f).dy];
      expect([...tops]..sort(), tops);
      expect(find.textContaining('Organizatör:'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('bugün, geçmiş ve arşivli düğünler', (tester) async {
      final (events, _, _) = await openPanel(
        tester,
        assigned: listOf([
          wedding(id: 't', owner: 'c1', dateKey: '2027-01-10'),
          wedding(id: 'x', owner: 'c1', archived: true),
        ]),
      );
      expect(
        find.text('1 düğün sana atandı. En yakını bugün.'),
        findsOneWidget,
      );
      events.emitAssigned(
        listOf([
          wedding(id: 'p', owner: 'c1', dateKey: '2026-12-01'),
          wedding(id: 'x', owner: 'c1', archived: true),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 düğün sana atandı.'), findsOneWidget);
      expect(find.byType(EventHeroCard), findsNothing);
      expect(find.byType(ArchiveRow), findsNothing);
    });

    testWidgets('bekleme etiketi S05 kuralıyla', (tester) async {
      await openPanel(tester, assigned: listOf([near], pending: {'a'}));
      expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsOneWidget);
    });

    testWidgets('boş durum: arşivli düğün sayılmaz', (tester) async {
      await openPanel(
        tester,
        assigned: listOf([wedding(owner: 'c1', archived: true)]),
      );
      expect(find.byType(EmptyArch), findsOneWidget);
      expect(find.text('Henüz sana atanmış düğün yok'), findsOneWidget);
      expect(
        find.text(
          'Kodunu çiftle paylaş; seni eklediklerinde düğün burada görünür.',
        ),
        findsOneWidget,
      );
      expect(codeCard, findsOneWidget);
      expect(find.text('Merhaba, Selin'), findsNothing);
    });

    testWidgets('liste yüklenirken ve hatada kod kartı yok', (tester) async {
      final (events, _, _) = await openPanel(tester, noList: true);
      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(codeCard, findsNothing);
      events.failAssigned(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğünler yüklenemedi.'), findsOneWidget);
      expect(find.text(_network), findsOneWidget);
      expect(codeCard, findsNothing);
      events.assigned = listOf([near]);
      await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.byType(EventHeroCard), findsOneWidget);
      expect(codeCard, findsOneWidget);
    });

    testWidgets('10 saniyede liste gelmezse hata', (tester) async {
      await openPanel(tester, noList: true, settle: false);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.text('Düğünler yüklenemedi.'), findsOneWidget);
    });

    testWidgets('karta dokununca plan özeti açılır', (tester) async {
      final (events, _, _) = await openPanel(tester, assigned: listOf([near]));
      events.docs['a'] = docOf(near);
      await tester.tap(find.byType(EventHeroCard));
      await tester.pumpAndSettle();
      expect(find.byType(PlanView), findsOneWidget);
      expect(find.byTooltip('Düğün ayarları'), findsNothing);
    });
  });

  group('AC-4.11 kod hazırlama', () {
    testWidgets('kod gösterimi ve düğmeler', (tester) async {
      await openPanel(tester);
      expect(find.text('7K3Q-9XMP'), findsOneWidget);
      expect(
        find.text(
          'Çift bu kodu yazınca adını görür ve seni düğününe ekleyebilir.',
        ),
        findsOneWidget,
      );
      for (final label in ['Kopyala', 'Paylaş', 'Yeni kod al']) {
        expect(enabled(tester, label), isTrue, reason: label);
      }
      final copy = tester.getRect(button('Kopyala'));
      final share = tester.getRect(button('Paylaş'));
      expect(copy.width, closeTo(share.width, .01));
      expect(share.left - copy.right, closeTo(8, .01));
    });

    testWidgets('birden çok kod varsa alfabetik ilk', (tester) async {
      await openPanel(tester, own: ownOf(['MMMMMMMM', 'AAAAAAAA']));
      expect(find.text('AAAA-AAAA'), findsOneWidget);
    });

    testWidgets('sunucudan boş liste gelince bir kez oluşturulur', (
      tester,
    ) async {
      final (_, codes, _) = await openPanel(tester, own: ownOf(const []));
      expect(codes.args['create'], ['u1', 'Selin Kaya']);
      expect(codes.count('create'), 1);
      expect(find.text('K7Q3-M9XP'), findsOneWidget);
    });

    testWidgets('önbellekten boş liste kod oluşturmaz', (tester) async {
      final (_, codes, _) = await openPanel(
        tester,
        own: ownOf(const [], cache: true),
        settle: false,
      );
      await tester.pump();
      await tester.pump();
      expect(codes.count('create'), 0);
      expect(find.text('Kod hazırlanıyor'), findsOneWidget);
      for (final label in ['Kopyala', 'Paylaş', 'Yeni kod al']) {
        expect(enabled(tester, label), isFalse, reason: label);
      }
      codes.emit(ownOf(['7K3Q9XMP'], cache: true));
      await tester.pump();
      expect(find.text('7K3Q-9XMP'), findsOneWidget);
    });

    testWidgets('10 saniyede kod yoksa Kod alınamadı; sonra gelen kod', (
      tester,
    ) async {
      final (_, codes, _) = await openPanel(
        tester,
        noCode: true,
        settle: false,
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Kod hazırlanıyor'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.text('Kod alınamadı.'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Kod alınamadı.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Tekrar dene'), findsOneWidget);
      codes.emit(ownOf(['7K3Q9XMP']));
      await tester.pump();
      expect(find.text('Kod alınamadı.'), findsNothing);
      expect(find.text('7K3Q-9XMP'), findsOneWidget);
    });

    testWidgets('akış hatasında Kod alınamadı; Tekrar dene yeniden abone', (
      tester,
    ) async {
      final (_, codes, _) = await openPanel(
        tester,
        noCode: true,
        settle: false,
      );
      await tester.pump();
      codes.fail(const EventException(EventFailure.unknown));
      await tester.pump();
      expect(find.text('Kod alınamadı.'), findsOneWidget);
      codes.own = ownOf(['7K3Q9XMP']);
      await tester.tap(find.widgetWithText(TextButton, 'Tekrar dene'));
      await tester.pump();
      await tester.pump();
      expect(codes.watched, ['u1', 'u1']);
      expect(find.text('7K3Q-9XMP'), findsOneWidget);
    });

    testWidgets('create başarısızsa Kod alınamadı; Tekrar dene yeniden dener', (
      tester,
    ) async {
      final (_, codes, _) = await openPanel(
        tester,
        own: ownOf(const []),
        settle: false,
        codeErrors: const {'create': EventException(EventFailure.network)},
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text('Kod alınamadı.'), findsOneWidget);
      codes.errors.remove('create');
      await tester.tap(find.widgetWithText(TextButton, 'Tekrar dene'));
      await tester.pump();
      await tester.pump();
      expect(codes.count('create'), 2);
      expect(find.text('K7Q3-M9XP'), findsOneWidget);
    });

    testWidgets('create sürerken Tekrar dene ikinci create başlatmaz', (
      tester,
    ) async {
      final codes = FakeOrganizerCodeRepository(own: ownOf(const []));
      codes.gates['create'] = Completer<void>();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(authUser()),
        profiles: FakeProfileRepository()
          ..initial = snap(
            appUser(role: UserRole.organizer, name: 'Selin Kaya'),
          ),
        codes: codes,
        settle: false,
      );
      await tester.pump();
      await tester.pump();
      expect(codes.count('create'), 1);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('Kod alınamadı.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Tekrar dene'));
      await tester.pump();
      await tester.pump();
      expect(codes.count('create'), 1);
      codes.gates['create']!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text('K7Q3-M9XP'), findsOneWidget);
      expect(codes.count('create'), 1);
    });
  });

  group('AC-4.11 ad eşitleme', () {
    testWidgets('koddaki ad farklıysa bir kez syncName', (tester) async {
      final (_, codes, _) = await openPanel(
        tester,
        own: ownOf(['7K3Q9XMP'], name: 'Selin Ak'),
      );
      expect(codes.args['syncName'], ['7K3Q9XMP', 'Selin Kaya']);
      codes.emit(ownOf(['7K3Q9XMP'], name: 'Selin Ak'));
      await tester.pumpAndSettle();
      expect(codes.count('syncName'), 1);
    });

    testWidgets('önbellek görüntüsünde eşitleme yok', (tester) async {
      final (_, codes, _) = await openPanel(
        tester,
        own: ownOf(['7K3Q9XMP'], name: 'Selin Ak', cache: true),
      );
      expect(codes.count('syncName'), 0);
    });

    testWidgets('ad aynıysa çağrılmaz; ad değişince bir kez', (tester) async {
      final (_, codes, profiles) = await openPanel(tester);
      expect(codes.count('syncName'), 0);
      profiles.emit(
        snap(appUser(role: UserRole.organizer, name: 'Selin Yıldız')),
      );
      await tester.pumpAndSettle();
      expect(codes.args['syncName'], ['7K3Q9XMP', 'Selin Yıldız']);
      profiles.emit(
        snap(appUser(role: UserRole.organizer, name: 'Selin Yıldız')),
      );
      await tester.pumpAndSettle();
      expect(codes.count('syncName'), 1);
      expect(find.text('Merhaba, Selin'), findsNothing, reason: 'boş liste');
    });

    testWidgets('syncName hatası gösterilmez', (tester) async {
      final codes = FakeOrganizerCodeRepository(
        own: ownOf(['7K3Q9XMP'], name: 'Selin Ak'),
      )..errors['syncName'] = const EventException(EventFailure.unknown);
      await pumpApp(
        tester,
        auth: FakeAuthRepository(authUser()),
        profiles: FakeProfileRepository()
          ..initial = snap(
            appUser(role: UserRole.organizer, name: 'Selin Kaya'),
          ),
        codes: codes,
      );
      expect(codes.count('syncName'), 1);
      expect(find.byType(ErrorBox), findsNothing);
    });
  });

  group('AC-4.11 kod kartı düğmeleri', () {
    testWidgets('Kopyala panoya yazar ve 2 saniye Kopyalandı', (tester) async {
      final written = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') written.add(call.arguments);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openPanel(tester);
      await tester.tap(button('Kopyala'));
      await tester.pump();
      expect(written, [
        {'text': '7K3Q-9XMP'},
      ]);
      expect(find.text('Kopyalandı'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.text('Kopyalandı'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Kopyalandı'), findsNothing);
      expect(find.text('Kopyala'), findsOneWidget);
    });

    testWidgets('Paylaş paylaşım metnini gönderir', (tester) async {
      final (_, codes, _) = await openPanel(tester);
      await tester.tap(button('Paylaş'));
      await tester.pumpAndSettle();
      expect(codes.shared, ['DüğünPlan organizatör kodum: 7K3Q-9XMP']);
      expect(find.byType(ErrorBox), findsNothing);
    });

    testWidgets('Yeni kod al: Vazgeç değiştirmez', (tester) async {
      final (_, codes, _) = await openPanel(tester);
      await tester.tap(button('Yeni kod al'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni kod alınsın mı?'), findsOneWidget);
      expect(
        find.text(
          'Eski kod artık çalışmaz. Seni daha önce ekleyen çiftlerin düğünleri listende kalır.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(codes.count('regenerate'), 0);
    });

    testWidgets('Yeni kod al: Hazırlanıyor, düğmeler kapalı, yeni kod', (
      tester,
    ) async {
      final (_, codes, _) = await openPanel(tester);
      final gate = Completer<void>();
      codes.gates['regenerate'] = gate;
      await tester.tap(button('Yeni kod al'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Yeni kod al'),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(codes.args['regenerate'], ['u1', 'Selin Kaya']);
      expect(find.text('Hazırlanıyor'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(enabled(tester, 'Kopyala'), isFalse);
      expect(enabled(tester, 'Paylaş'), isFalse);
      await tester.tap(button('Kopyala'), warnIfMissed: false);
      await tester.pump();
      expect(find.text('Kopyalandı'), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('K7Q3-M9XP'), findsOneWidget);
      expect(find.text('Hazırlanıyor'), findsNothing);
      expect(codes.count('regenerate'), 1);
    });

    const failures = {
      EventFailure.network: _network,
      EventFailure.permissionDenied: 'Bir sorun oluştu. Tekrar dene.',
      EventFailure.unknown: 'Bir sorun oluştu. Tekrar dene.',
    };
    for (final MapEntry(key: failure, value: text) in failures.entries) {
      testWidgets(
        'Yeni kod al ${failure.name} hatası; sonraki işlemde silinir',
        (tester) async {
          final (_, codes, _) = await openPanel(tester);
          codes.errors['regenerate'] = EventException(failure);
          await tester.tap(button('Yeni kod al'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Yeni kod al'),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: codeCard,
              matching: find.widgetWithText(ErrorBox, text),
            ),
            findsOneWidget,
          );
          expect(find.text('7K3Q-9XMP'), findsOneWidget);
          await tester.tap(button('Paylaş'));
          await tester.pumpAndSettle();
          expect(find.byType(ErrorBox), findsNothing);
        },
      );
    }
  });
}

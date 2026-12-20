// AC-4.1, AC-4.2, AC-4.3
import 'dart:async';

import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/auth/domain/account.dart';
import 'package:dugunplan/features/events/domain/events.dart';
import 'package:dugunplan/features/events/presentation/event_model.dart';
import 'package:dugunplan/features/events/presentation/event_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show FakeAccount, Profiles, profile, identity;

class Store implements WeddingEventRepository {
  WeddingEvent? current;
  final changes = StreamController<List<WeddingEvent>>.broadcast();
  @override
  Stream<List<WeddingEvent>> list(EventPageKey key) async* {
    yield [?current];
    yield* changes.stream;
  }

  @override
  Stream<WeddingEvent?> watch(String id) => Stream.value(current);
  @override
  Future<void> save(EventDraft draft, WeddingEvent? original) async =>
      update(draft, false);
  @override
  Future<void> archive(WeddingEvent event) async => update((
    title: event.title,
    dateKey: event.dateKey,
    city: event.city,
    organizerUid: null,
  ), true);
  void update(EventDraft d, bool archived) {
    current = WeddingEvent(
      id: '12345678901234567890',
      ownerUid: 'person',
      organizerUid: d.organizerUid,
      title: d.title,
      dateKey: d.dateKey,
      city: d.city,
      archived: archived,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    changes.add([current!]);
  }
}

class PendingStore extends Store {
  final pending = Completer<void>();
  int writes = 0;
  @override
  Future<void> save(EventDraft draft, WeddingEvent? original) {
    writes++;
    return pending.future;
  }
}

void main() {
  testWidgets('AC-4.6 Düğün alanları ve tarih biçimi', (t) async {
    await t.pumpWidget(
      const ProviderScope(child: MaterialApp(home: EventEditor('new'))),
    );
    await t.pumpAndSettle();
    for (final icon in [
      Icons.favorite_border,
      Icons.calendar_today_outlined,
      Icons.location_on_outlined,
      Icons.badge_outlined,
    ]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
    expect(find.text('Tarih (GG.AA.YYYY)'), findsOneWidget);
    expect(t.getTopLeft(find.text('Yeni düğün')).dy, lessThan(90));
  });

  const EventDraft sample = (
    title: 'Yaz',
    dateKey: '2028-02-29',
    city: 'Mersin',
    organizerUid: null,
  );
  test('AC-4.4 Geçersiz kimlik ve yetkisiz form kapalı', () {
    for (final id in ['', '1234', 'a/b', 'a' * 21, '_' * 20]) {
      expect(guard(Stage.verified, '/events/edit/$id', 'couple'), '/profile');
    }
    expect(guard(Stage.verified, '/events/edit/${'a' * 20}', 'couple'), isNull);
    for (final role in ['vendor', 'admin', 'organizer', null]) {
      expect(guard(Stage.verified, '/events/edit/new', role), '/profile');
    }
  });
  test('AC-4.5 İkinci gönderim yazma başlatmaz', () async {
    final store = PendingStore();
    final c = ProviderContainer(
      overrides: [eventsProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    final vm = c.read(mutationProvider.notifier);
    final first = vm.submit(null, sample);
    expect(await vm.submit(null, sample), 'İşlem sürüyor.');
    expect(store.writes, 1);
    store.pending.complete();
    expect(await first, isNull);
  });
  for (final size in [const Size(360, 800), const Size(412, 915)]) {
    testWidgets('AC-4.4 Form klavye, büyük yazı ve geçersiz atama $size', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(t.view.reset);
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final store = Store();
      await t.pumpWidget(
        ProviderScope(
          overrides: [eventsProvider.overrideWithValue(store)],
          child: const MaterialApp(home: EventEditor('new')),
        ),
      );
      await t.pumpAndSettle();
      final fields = find.byType(TextFormField);
      for (final item in [
        'Şule ve İlker',
        '29.02.2028',
        'İstanbul',
        'xx/yy',
      ].asMap().entries) {
        await t.enterText(fields.at(item.key), item.value);
      }
      await t.ensureVisible(find.text('Kaydet'));
      await t.pumpAndSettle();
      await t.tap(find.text('Kaydet'));
      await t.pumpAndSettle();
      expect(find.text('Kimliği kontrol et.'), findsOneWidget);
      expect(store.current, isNull);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('AC-4.5 Güncellenen kayıt eski taslakla ezilmez', (t) async {
    final store = Store()..update(sample, false);
    final original = store.current!;
    final newer = WeddingEvent(
      id: original.id,
      ownerUid: original.ownerUid,
      organizerUid: null,
      title: 'Yeni',
      city: original.city,
      dateKey: original.dateKey,
      archived: false,
      createdAt: original.createdAt,
      updatedAt: DateTime.utc(2027),
    );
    Future<void> render(WeddingEvent event) => t.pumpWidget(
      ProviderScope(
        overrides: [eventsProvider.overrideWithValue(store)],
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: EventForm(event))),
        ),
      ),
    );
    await render(original);
    await t.pumpAndSettle();
    await render(newer);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Kaydet'));
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
    expect(find.textContaining('Düğün değişti'), findsOneWidget);
    expect(store.current, same(original));
  });
  testWidgets('AC-4.5 Rol değişince düğün listesi kapanır', (t) async {
    final repo = Profiles()..value = profile('Gül', 'couple');
    final store = Store()..update(sample, false);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          eventsProvider.overrideWithValue(store),
          accountProvider.overrideWithValue(FakeAccount()..current = identity),
          profilesProvider.overrideWithValue(repo),
        ],
        child: const DugunPlan(),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Düğünlerim'));
    await t.pumpAndSettle();
    expect(find.text('Yaz'), findsOneWidget);
    repo.updates.add(profile('Gül', 'couple', actual: 'vendor'));
    await t.pumpAndSettle();
    expect(find.text('Yaz'), findsNothing);
    expect(find.text('Düğün oluştur'), findsNothing);
    expect(find.text('Rolün: Tedarikçi'), findsOneWidget);
  });

  test('Gerçek takvim günü ve artık yıl', () {
    expect(dateKeyOf('29.02.2028'), '2028-02-29');
    for (final d in ['29.02.2100', '31.04.2027', '00.00.0000', '1.2.27']) {
      expect(dateKeyOf(d), isNull);
    }
  });
  test('Yalnız gerçek rol kendi sayfasına geçer', () {
    expect(guard(Stage.verified, '/events/edit/new', 'organizer'), '/profile');
    expect(guard(Stage.verified, '/organizer', 'couple'), '/profile');
    expect(guard(Stage.verified, '/home', 'vendor'), '/profile');
    expect(guard(Stage.verified, '/organizer', 'organizer'), isNull);
  });
  testWidgets('Organizatör yalnız okur', (t) async {
    await t.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final store = Store()
      ..update((
        title: 'Yaz düğünü',
        city: 'Mersin',
        dateKey: '2027-08-01',
        organizerUid: 'org',
      ), false);
    await t.pumpWidget(
      ProviderScope(
        overrides: [eventsProvider.overrideWithValue(store)],
        child: const MaterialApp(home: EventList('org', true)),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Yaz düğünü'), findsOneWidget);
    for (final title in ['Düzenle', 'Düğün oluştur', 'Arşivle']) {
      expect(find.text(title), findsNothing);
    }
  });
  testWidgets('Çift oluşturur, düzenler ve onayla arşivler', (t) async {
    await t.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final store = Store();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          eventsProvider.overrideWithValue(store),
          accountProvider.overrideWithValue(FakeAccount()..current = identity),
          profilesProvider.overrideWithValue(
            Profiles()..value = profile('Gül', 'couple'),
          ),
        ],
        child: const DugunPlan(),
      ),
    );
    await t.pumpAndSettle();
    Future<void> tap(String title) async {
      final f = find.text(title).last;
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Düğünlerim');
    await tap('Düğün oluştur');
    await tap('Kaydet');
    expect(store.current, isNull);
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Gül ve Can');
    await t.enterText(fields.at(1), '18.07.2027');
    await t.enterText(fields.at(2), 'Mersin');
    await tap('Kaydet');
    expect(find.text('Gül ve Can'), findsOneWidget);
    await tap('Düzenle');
    expect(t.widget<TextField>(find.byType(TextField).at(1)).readOnly, isTrue);
    await t.enterText(fields.at(2), 'Malatya');
    await tap('Kaydet');
    expect(find.text('Malatya'), findsOneWidget);
    await tap('Arşivle');
    await tap('Vazgeç');
    expect(store.current!.archived, isFalse);
    await tap('Arşivle');
    await tap('Arşivle');
    expect(find.text('Arşivde'), findsOneWidget);
    expect(find.text('Düzenle'), findsNothing);
  });
}

# Yeniden geliştirme • İzlenebilirlik

| Prompt | Kaynak | Kabul | Kanıt |
|---|---|---|---|
| [P-1.7](../prompts/01-project-setup.md) | [Oturum](../lib/app/router.dart), [hata ekranı](../lib/core/widgets/shared.dart) | AC-1.7 • PASS | [Kimlik akışını yeniden dinleme](../test/widget_test.dart) |
| [P-1.8](../prompts/01-project-setup.md) | [GoRouter](../lib/app/router.dart) | AC-1.8 • PASS | [51 rota ve durum birleşimi](../test/widget_test.dart) |
| P-1.3 | [Android başlangıcı](../lib/main.dart) | Tam APK ve gerçek cihaz açık | [Günlük](execution-log.md) |
| [P-2.1](../prompts/02-database-implementation.md) | [15 model](../docs/modules/02-database-implementation.md) | AC-2.1 • PASS | [Test](../test/records_test.dart) |
| [P-2.2](../prompts/02-database-implementation.md) | [Şema](../lib/core/data/record_codec.dart) | AC-2.2 • PASS | [Test](../test/records_test.dart) |
| [P-2.3](../prompts/02-database-implementation.md) | [Zaman damgaları](../lib/core/data/firestore_records.dart) | AC-2.3 • PASS | [Test](../test/firestore_fields_test.dart) |
| [P-2.4](../prompts/02-database-implementation.md) | [Belge kimliği](../lib/core/data/record_codec.dart) | AC-2.4 • PASS | [Test](../test/records_test.dart) |
| [P-2.5](../prompts/02-database-implementation.md) | [Yerel erişim](../firestore.rules) | AC-2.5 • PASS | [Test](../rules-tests/deny.test.mjs) |

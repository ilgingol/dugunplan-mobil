# DüğünPlan · İzlenebilirlik

Her satır bir alt promptu aynı numaralı kabul kriterine bağlar. Sonuçlar [uygulama günlüğündeki](execution-log.md) aşama kayıtlarına dayanır. [Modül dizini](../prompts/README.md)

## P01 · Mimari ve Kurulum

| Prompt | Kaynak | Kriter | Test veya kayıt | Durum |
|---|---|---|---|---|
| [P-1.1](../prompts/01-project-setup.md#p-1-1) | [theme.dart](../lib/core/theme/theme.dart) | AC-1.1 | [widget_test.dart](../test/widget_test.dart) | Form geçti, renk için AC-1.4 |
| [P-1.2](../prompts/01-project-setup.md#p-1-2) | [router.dart](../lib/app/router.dart) | AC-1.2 | [widget_test.dart](../test/widget_test.dart) | Geçti |
| [P-1.3](../prompts/01-project-setup.md#p-1-3) | [main.dart](../lib/main.dart) | AC-1.3 | [execution-log.md](../docs/execution-log.md) | P01 cihaz testi yapılmadı |
| [P-1.4](../prompts/01-project-setup.md#p-1-4) | [theme.dart](../lib/core/theme/theme.dart) | AC-1.4 | [widget_test.dart](../test/widget_test.dart) | Geçti |
| [P-1.5](../prompts/01-project-setup.md#p-1-5) | [atelier.dart](../lib/core/widgets/atelier.dart) | AC-1.5 | [widget_test.dart](../test/widget_test.dart) | Giriş geçti, ana sayfa açık |
| [P-1.6](../prompts/01-project-setup.md#p-1-6) | [pubspec.yaml](../pubspec.yaml) | AC-1.6 | [execution-log.md](../docs/execution-log.md) | Kısmi, arşiv eşitliği sınanmadı |
| [P-1.7](../prompts/01-project-setup.md#p-1-7) | [router.dart](../lib/app/router.dart) | AC-1.7 | [widget_test.dart](../test/widget_test.dart) | Geçti |
| [P-1.8](../prompts/01-project-setup.md#p-1-8) | [router.dart](../lib/app/router.dart) | AC-1.8 | [widget_test.dart](../test/widget_test.dart) | Geçti |

## P02 · Firebase ve Veri Modeli

| Prompt | Kaynak | Kriter | Test veya kayıt | Durum |
|---|---|---|---|---|
| [P-2.1](../prompts/02-database-implementation.md#p-2-1) | [collections.dart](../lib/core/data/collections.dart) | AC-2.1 | [records_test.dart](../test/records_test.dart) | Geçti |
| [P-2.2](../prompts/02-database-implementation.md#p-2-2) | [record_codec.dart](../lib/core/data/record_codec.dart) | AC-2.2 | [records_test.dart](../test/records_test.dart) | Geçti |
| [P-2.3](../prompts/02-database-implementation.md#p-2-3) | [firestore_records.dart](../lib/core/data/firestore_records.dart) | AC-2.3 | [firestore_fields_test.dart](../test/firestore_fields_test.dart) | Geçti |
| [P-2.4](../prompts/02-database-implementation.md#p-2-4) | [record_codec.dart](../lib/core/data/record_codec.dart) | AC-2.4 | [records_test.dart](../test/records_test.dart) | Geçti |
| [P-2.5](../prompts/02-database-implementation.md#p-2-5) | [firestore.rules](../firestore.rules) | AC-2.5 | [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |

## P03 · Kimlik Doğrulama ve Profil

| Prompt | Kaynak | Kriter | Test veya kayıt | Durum |
|---|---|---|---|---|
| [P-3.1](../prompts/03-authentication.md#p-3-1) | [session.dart](../lib/app/session.dart) | AC-3.1 | [auth_test.dart](../test/auth_test.dart) | Geçti |
| [P-3.2](../prompts/03-authentication.md#p-3-2) | [firebase_profiles.dart](../lib/features/auth/data/firebase_profiles.dart) | AC-3.2 | [auth_test.dart](../test/auth_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |
| [P-3.3](../prompts/03-authentication.md#p-3-3) | [firebase_account.dart](../lib/features/auth/data/firebase_account.dart) | AC-3.3 | [auth_test.dart](../test/auth_test.dart) | Flutter geçti, cihaz testi açık |
| [P-3.4](../prompts/03-authentication.md#p-3-4) | [session_streams.dart](../lib/core/data/session_streams.dart) | AC-3.4 | [session_streams_test.dart](../test/session_streams_test.dart) | Geçti |
| [P-3.5](../prompts/03-authentication.md#p-3-5) | [account_page.dart](../lib/features/auth/presentation/account_page.dart) | AC-3.5 | [widget_test.dart](../test/widget_test.dart) · [auth_test.dart](../test/auth_test.dart) | Geçti |
| [P-3.6](../prompts/03-authentication.md#p-3-6) | [shared.dart](../lib/core/widgets/shared.dart) | AC-3.6 | [widget_test.dart](../test/widget_test.dart) | Geçti |
| [P-3.7](../prompts/03-authentication.md#p-3-7) | [account_page.dart](../lib/features/auth/presentation/account_page.dart) | AC-3.7 | [auth_test.dart](../test/auth_test.dart) · [widget_test.dart](../test/widget_test.dart) | Rol talebi geçti, ilk seçim kodda kontrol edildi |
| [P-3.8](../prompts/03-authentication.md#p-3-8) | [profile_page.dart](../lib/features/profile/presentation/profile_page.dart) | AC-3.8 | [auth_test.dart](../test/auth_test.dart) | Geçti |

## P04 · Düğün Yönetimi

| Prompt | Kaynak | Kriter | Test veya kayıt | Durum |
|---|---|---|---|---|
| [P-4.1](../prompts/04-event-management.md#p-4-1) | [events.dart](../lib/features/events/domain/events.dart) | AC-4.1 | [events_test.dart](../test/events_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |
| [P-4.2](../prompts/04-event-management.md#p-4-2) | [firebase_events.dart](../lib/features/events/data/firebase_events.dart) | AC-4.2 | [events_test.dart](../test/events_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |
| [P-4.3](../prompts/04-event-management.md#p-4-3) | [event_pages.dart](../lib/features/events/presentation/event_pages.dart) | AC-4.3 | [events_test.dart](../test/events_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |
| [P-4.4](../prompts/04-event-management.md#p-4-4) | [router.dart](../lib/app/router.dart) | AC-4.4 | [events_test.dart](../test/events_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | Geçti |
| [P-4.5](../prompts/04-event-management.md#p-4-5) | [event_model.dart](../lib/features/events/presentation/event_model.dart) | AC-4.5 | [events_test.dart](../test/events_test.dart) | Geçti |
| [P-4.6](../prompts/04-event-management.md#p-4-6) | [event_pages.dart](../lib/features/events/presentation/event_pages.dart) | AC-4.6 | [events_test.dart](../test/events_test.dart) | Flutter geçti, son A32 kontrolü açık |

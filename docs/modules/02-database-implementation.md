# P02 · Firebase ve veri modeli

[Promptlar](../../prompts/02-database-implementation.md) · [Veri sözlüğü](../04-database-design.md) · [Test sonuçları](../execution-log.md)

P01 oturum akışı ve Firebase bağlantısı korunur. Modeller belge kimliğini yoldan alır. Dönüştürücüler alan kümesini, türleri ve değerleri doğrular. Uygulama ekranlarına yeni işlem eklenmez.

| Koleksiyon | Model ve depo arayüzü | Dönüşüm |
|---|---|---|
| `users` | [Model](../../lib/features/auth/domain/users.dart) | [DTO](../../lib/features/auth/data/users_dto.dart) |
| `bookings` | [Model](../../lib/features/bookings/domain/bookings.dart) | [DTO](../../lib/features/bookings/data/bookings_dto.dart) |
| `budgets` | [Model](../../lib/features/budget/domain/budgets.dart) | [DTO](../../lib/features/budget/data/budgets_dto.dart) |
| `expenses` | [Model](../../lib/features/budget/domain/expenses.dart) | [DTO](../../lib/features/budget/data/expenses_dto.dart) |
| `events` | [Model](../../lib/features/events/domain/events.dart) | [DTO](../../lib/features/events/data/events_dto.dart) |
| `guests` | [Model](../../lib/features/guests/domain/guests.dart) | [DTO](../../lib/features/guests/data/guests_dto.dart) |
| `rsvps` | [Model](../../lib/features/guests/domain/rsvps.dart) | [DTO](../../lib/features/guests/data/rsvps_dto.dart) |
| `payments` | [Model](../../lib/features/payments/domain/payments.dart) | [DTO](../../lib/features/payments/data/payments_dto.dart) |
| `quotes` | [Model](../../lib/features/quotes/domain/quotes.dart) | [DTO](../../lib/features/quotes/data/quotes_dto.dart) |
| `reviews` | [Model](../../lib/features/reviews/domain/reviews.dart) | [DTO](../../lib/features/reviews/data/reviews_dto.dart) |
| `tables` | [Model](../../lib/features/tables/domain/tables.dart) | [DTO](../../lib/features/tables/data/tables_dto.dart) |
| `tasks` | [Model](../../lib/features/tasks/domain/tasks.dart) | [DTO](../../lib/features/tasks/data/tasks_dto.dart) |
| `vendor_services` | [Model](../../lib/features/vendors/domain/vendor_services.dart) | [DTO](../../lib/features/vendors/data/vendor_services_dto.dart) |
| `vendors` | [Model](../../lib/features/vendors/domain/vendors.dart) | [DTO](../../lib/features/vendors/data/vendors_dto.dart) |
| `venues` | [Model](../../lib/features/vendors/domain/venues.dart) | [DTO](../../lib/features/vendors/data/venues_dto.dart) |

Yerel emülatör anonim ve doğrulanmış istemcilere erişim vermez. Bu kontrol canlı rol izinlerini sınamaz. 23 indeks tanımı yereldir.

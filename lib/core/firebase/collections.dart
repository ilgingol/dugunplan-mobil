/// docs/04-database-design.md içindeki 16 üst düzey koleksiyon (P-2.5, P-4.2).
abstract final class Collections {
  static const users = 'users';
  static const events = 'events';
  static const budgets = 'budgets';
  static const expenses = 'expenses';
  static const guests = 'guests';
  static const rsvps = 'rsvps';
  static const tables = 'tables';
  static const tasks = 'tasks';
  static const vendors = 'vendors';
  static const venues = 'venues';
  static const vendorServices = 'vendor_services';
  static const quotes = 'quotes';
  static const bookings = 'bookings';
  static const payments = 'payments';
  static const reviews = 'reviews';
  static const organizerCodes = 'organizer_codes';

  static const all = [
    users,
    events,
    budgets,
    expenses,
    guests,
    rsvps,
    tables,
    tasks,
    vendors,
    venues,
    vendorServices,
    quotes,
    bookings,
    payments,
    reviews,
    organizerCodes,
  ];
}

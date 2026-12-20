// P-2.1, P-2.2
final class Venue {
  final String id;
  final String vendorUid;
  final String name;
  final String city;
  final String address;
  final int capacity;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Venue({
    required this.id,
    required this.vendorUid,
    required this.name,
    required this.city,
    required this.address,
    required this.capacity,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class VenueRepository {
  Stream<Venue?> watch(String id);
  Future<void> save(Venue venue);
  Future<void> deactivate(String id);
}

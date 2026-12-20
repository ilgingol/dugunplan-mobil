// P-2.1, P-2.2
final class Vendor {
  final String id;
  final String name;
  final String nameNormalized;
  final String city;
  final String category;
  final String description;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Vendor({
    required this.id,
    required this.name,
    required this.nameNormalized,
    required this.city,
    required this.category,
    required this.description,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class VendorRepository {
  Stream<Vendor?> watch(String id);
  Future<void> save(Vendor vendor);
  Future<void> deactivate(String uid);
}

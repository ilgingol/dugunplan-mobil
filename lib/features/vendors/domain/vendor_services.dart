// P-2.1, P-2.2
final class VendorService {
  final String id;
  final String vendorUid;
  final String? venueId;
  final String name;
  final String category;
  final int priceMinor;
  final bool active;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  const VendorService({
    required this.id,
    required this.vendorUid,
    required this.venueId,
    required this.name,
    required this.category,
    required this.priceMinor,
    required this.active,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class VendorServiceRepository {
  Stream<VendorService?> watch(String id);
  Future<void> save(VendorService service);
  Future<void> deactivate(String id);
}

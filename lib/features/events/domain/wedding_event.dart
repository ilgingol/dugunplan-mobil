import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';
import '../../../core/model/values.dart';
import 'organizer_code.dart';

/// events koleksiyonu. Tek sahip, en fazla bir organizatör.
///
/// Organizatör alanları (organizerUid, organizerName, organizerCode) üçü
/// birlikte bulunur veya hiçbiri bulunmaz (P-4.2).
class WeddingEvent {
  const WeddingEvent({
    required this.id,
    required this.ownerUid,
    this.organizerUid,
    this.organizerName,
    this.organizerCode,
    required this.title,
    required this.dateKey,
    required this.city,
    required this.archived,
  });

  factory WeddingEvent.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'ownerUid',
      'organizerUid',
      'organizerName',
      'organizerCode',
      'title',
      'dateKey',
      'city',
      'archived',
    });
    final ownerUid = r.id('ownerUid');
    final organizerUid = r.optionalId('organizerUid');
    final organizerName = r.optionalText('organizerName', min: 2, max: 60);
    final rawCode = data['organizerCode'];
    if (rawCode != null && rawCode is! String) {
      throw r.error('organizerCode', 'beklenen tür String');
    }
    final organizerCode = rawCode == null
        ? null
        : Values.organizerCode(collection, 'organizerCode', rawCode as String);
    final present = [organizerUid, organizerName, organizerCode];
    if (present.any((v) => v != null) && present.any((v) => v == null)) {
      throw r.error('organizerUid', 'organizatör alanları birlikte bulunmalı');
    }
    if (organizerUid == ownerUid) {
      throw r.error('organizerUid', 'sahip organizatör olamaz');
    }
    return WeddingEvent(
      id: r.documentId(id),
      ownerUid: ownerUid,
      organizerUid: organizerUid,
      organizerName: organizerName,
      organizerCode: organizerCode,
      title: r.text('title', min: 2, max: 80),
      dateKey: r.dateKey('dateKey'),
      city: r.text('city', min: 2, max: 40),
      archived: r.boolean('archived'),
    );
  }

  static const collection = Collections.events;

  final String id;
  final String ownerUid;
  final String? organizerUid;
  final String? organizerName;
  final String? organizerCode;
  final String title;
  final String dateKey;
  final String city;
  final bool archived;

  bool get hasOrganizer => organizerUid != null;

  Map<String, Object?> _fields() => {
    'ownerUid': ownerUid,
    'organizerUid': ?organizerUid,
    'organizerName': ?organizerName,
    'organizerCode': ?organizerCode,
    'title': title,
    'dateKey': dateKey,
    'city': city,
    'archived': archived,
  };

  Map<String, Object?> toMap() => WeddingEvent.fromMap(id, _fields())._fields();

  /// Sahip ve gün değişmez; organizatör withOrganizer ve withoutOrganizer
  /// ile değişir.
  WeddingEvent copyWith({String? title, String? city, bool? archived}) =>
      WeddingEvent(
        id: id,
        ownerUid: ownerUid,
        organizerUid: organizerUid,
        organizerName: organizerName,
        organizerCode: organizerCode,
        title: title ?? this.title,
        dateKey: dateKey,
        city: city ?? this.city,
        archived: archived ?? this.archived,
      );

  WeddingEvent withOrganizer(OrganizerCode code) => WeddingEvent(
    id: id,
    ownerUid: ownerUid,
    organizerUid: code.uid,
    organizerName: code.displayName,
    organizerCode: code.code,
    title: title,
    dateKey: dateKey,
    city: city,
    archived: archived,
  );

  WeddingEvent withoutOrganizer() => WeddingEvent(
    id: id,
    ownerUid: ownerUid,
    title: title,
    dateKey: dateKey,
    city: city,
    archived: archived,
  );

  @override
  bool operator ==(Object other) =>
      other is WeddingEvent &&
      other.id == id &&
      other.ownerUid == ownerUid &&
      other.organizerUid == organizerUid &&
      other.organizerName == organizerName &&
      other.organizerCode == organizerCode &&
      other.title == title &&
      other.dateKey == dateKey &&
      other.city == city &&
      other.archived == archived;

  @override
  int get hashCode => Object.hash(
    id,
    ownerUid,
    organizerUid,
    organizerName,
    organizerCode,
    title,
    dateKey,
    city,
    archived,
  );
}

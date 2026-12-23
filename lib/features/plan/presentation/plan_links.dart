import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// S07'nin bölümleri, ekrandaki sırayla (P-5.4).
enum PlanSection { tasks, budget, guests, tables }

/// Bölümün kendi ekranını açar.
typedef PlanOpener = void Function(BuildContext context, String eventId);

/// Bölüm haritası. Haritada bulunmayan bölüm "Yakında" görünür, dokunulamaz
/// ve hiçbir okuma yapmaz. Sonraki modüller kendi satırını ekler: P06
/// budget, P07 guests, P08 tables, P09 tasks; ör.
/// `PlanSection.budget: (context, id) => context.push(Paths.budget(id))`.
final planLinksProvider = Provider<Map<PlanSection, PlanOpener>>(
  (ref) => const {},
);

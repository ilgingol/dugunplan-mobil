import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../account/domain/app_user.dart';

/// S07'nin bölümleri, ekrandaki sırayla (P-5.4).
enum PlanSection { tasks, budget, guests, tables }

/// Bölümün kendi ekranını açar.
typedef PlanOpener = void Function(BuildContext context, String eventId);

/// S08'i oturumdaki rolün yolunda açar (P-6.4); rol yoksa bir şey yapmaz.
void openBudget(BuildContext context, String eventId) {
  final role = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(sessionProvider).state.shown?.role;
  final path = switch (role) {
    UserRole.couple => Paths.budget(eventId),
    UserRole.organizer => Paths.organizerBudget(eventId),
    _ => null,
  };
  if (path != null) context.push(path);
}

/// S10'u oturumdaki rolün yolunda açar (P-7.4); rol yoksa bir şey yapmaz.
void openGuests(BuildContext context, String eventId) {
  final role = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(sessionProvider).state.shown?.role;
  final path = switch (role) {
    UserRole.couple => Paths.guests(eventId),
    UserRole.organizer => Paths.organizerGuests(eventId),
    _ => null,
  };
  if (path != null) context.push(path);
}

/// S12'yi oturumdaki rolün yolunda açar (P-8.4); rol yoksa bir şey yapmaz.
void openSeating(BuildContext context, String eventId) {
  final role = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(sessionProvider).state.shown?.role;
  final path = switch (role) {
    UserRole.couple => Paths.seating(eventId),
    UserRole.organizer => Paths.organizerSeating(eventId),
    _ => null,
  };
  if (path != null) context.push(path);
}

/// Açılmış bölümler (P-6.4, P-7.4, P-8.4). P09 tasks satırını ekler.
const Map<PlanSection, PlanOpener> defaultPlanLinks = {
  PlanSection.budget: openBudget,
  PlanSection.guests: openGuests,
  PlanSection.tables: openSeating,
};

/// Bölüm haritası. Haritada bulunmayan bölüm "Yakında" görünür, dokunulamaz
/// ve hiçbir okuma yapmaz (P-5.4).
final planLinksProvider = Provider<Map<PlanSection, PlanOpener>>(
  (ref) => defaultPlanLinks,
);

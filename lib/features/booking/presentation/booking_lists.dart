import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import 'booking_controllers.dart';
import 'booking_texts.dart';

class TripsTab extends StatelessWidget {
  const TripsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = Get.find<SessionController>().user;
    final trips = Get.find<TripsController>();
    return Obx(
      () => switch (user.value) {
        null => StateMessage(
          icon: Icons.luggage_outlined,
          title: l10n.tripsGuestTitle,
          body: l10n.tripsGuestBody,
          actions: [
            FilledButton(
              onPressed: () => Get.toNamed<void>(Routes.login),
              child: Text(l10n.login),
            ),
          ],
        ),
        final account when !account.emailVerified => StateMessage(
          icon: Icons.mark_email_unread_outlined,
          title: l10n.emailUnverified,
          body: l10n.confirmEmailFirst,
          actions: [
            FilledButton(
              onPressed: () => Get.toNamed<void>(Routes.verifyEmail),
              child: Text(l10n.confirmEmail),
            ),
          ],
        ),
        // Cachée, une liste en attente animerait son indicateur sans fin.
        _ when !trips.opened.value => const SizedBox.shrink(),
        _ => _BookingList(
          trips,
          emptyTitle: l10n.noTripsTitle,
          emptyBody: l10n.noTripsBody,
        ),
      },
    );
  }
}

class HostBookingsPage extends GetView<HostBookingsController> {
  const HostBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.receivedBookings)),
      body: SafeArea(
        child: _BookingList(
          controller,
          emptyTitle: l10n.noReceivedTitle,
          emptyBody: l10n.noReceivedBody,
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList(
    this.controller, {
    required this.emptyTitle,
    required this.emptyBody,
  });

  final BookingListController controller;
  final String emptyTitle;
  final String emptyBody;

  Future<void> _open(String id) async {
    await Get.toNamed<void>(Routes.booking, arguments: id);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Obx(
      () => switch (controller.bookings.value) {
        Loading() => const Center(child: CircularProgressIndicator()),
        LoadFailed(:final failure) => LoadFailedMessage(
          failure,
          onRetry: controller.retry,
        ),
        Loaded(:final value) when value.items.isEmpty => StateMessage(
          icon: Icons.luggage_outlined,
          title: emptyTitle,
          body: emptyBody,
          actions: [
            OutlinedButton(
              onPressed: controller.retry,
              child: Text(l10n.refresh),
            ),
          ],
        ),
        Loaded(:final value) => RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.all(Space.md),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final booking in value.items)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: Space.sm,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox.square(
                      dimension: 56,
                      child: NetworkPhoto(booking.photoUrl),
                    ),
                  ),
                  title: Text(booking.listingTitle),
                  subtitle: Text(
                    '${stayDates(l10n, booking.checkIn, booking.checkOut)}\n'
                    '${bookingStatusText(l10n, booking)}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(booking.id),
                ),
              if (value.hasMore)
                TextButton(
                  onPressed: controller.loadingMore.value
                      ? null
                      : controller.loadMore,
                  child: Text(l10n.loadMore),
                ),
            ],
          ),
        ),
      },
    );
  }
}

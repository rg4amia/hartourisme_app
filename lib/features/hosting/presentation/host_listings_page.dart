import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/host_listing.dart';
import 'hosting_controllers.dart';

String statusText(AppLocalizations l10n, HostListing listing) =>
    switch (listing.status) {
      ListingStatus.draft => l10n.statusDraft,
      ListingStatus.pending => l10n.statusPending,
      ListingStatus.rejected => l10n.statusRejected,
      ListingStatus.approved =>
        listing.isActive ? l10n.statusOnline : l10n.statusHidden,
    };

class HostListingsPage extends GetView<HostListingsController> {
  const HostListingsPage({super.key});

  Future<void> _open([String? id]) async {
    await Get.toNamed<void>(Routes.hostListing, arguments: id);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myListings)),
      body: SafeArea(
        child: Obx(
          () => switch (controller.listings.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => LoadFailedMessage(
              failure,
              onRetry: controller.retry,
            ),
            Loaded(:final value) when value.isEmpty => StateMessage(
              icon: Icons.add_home_outlined,
              title: l10n.noListingsTitle,
              body: l10n.noListingsBody,
              actions: [
                FilledButton(onPressed: _open, child: Text(l10n.addListing)),
              ],
            ),
            Loaded(:final value) => RefreshIndicator(
              onRefresh: controller.load,
              child: ListView(
                padding: const EdgeInsets.all(Space.md),
                children: [
                  for (final listing in value)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: Space.sm,
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox.square(
                          dimension: 56,
                          child: NetworkPhoto(
                            listing.photos.firstOrNull?.thumbnailUrl,
                          ),
                        ),
                      ),
                      title: Text(listing.presentation.title),
                      subtitle: Text(statusText(l10n, listing)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(listing.id),
                    ),
                  const SizedBox(height: Space.md),
                  FilledButton(onPressed: _open, child: Text(l10n.addListing)),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}

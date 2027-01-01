import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_form.dart';
import '../domain/host_listing.dart';
import 'host_listings_page.dart';
import 'hosting_controllers.dart';
import 'listing_sections.dart';

/// Sommaire d'une annonce : ce qui est fait, ce qui manque, puis l'envoi.
class HostListingPage extends GetView<HostListingController> {
  const HostListingPage({super.key});

  Future<void> _open(Widget page) async {
    controller.failure.value = null;
    await Get.to<void>(() => page);
    controller.failure.value = null;
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteListingTitle),
        content: Text(l10n.deleteListingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && await controller.delete()) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final failure = controller.loadFailure.value;
    if (!controller.isReady) {
      return Scaffold(
        appBar: AppBar(),
        body: failure == null
            ? const Center(child: CircularProgressIndicator())
            : LoadFailedMessage(failure, onRetry: controller.load),
      );
    }
    final listing = controller.listing.value;
    return listing == null
        ? PresentationPage(controller)
        : _summary(context, listing);
  });

  Widget _summary(BuildContext context, HostListing listing) {
    final l10n = AppLocalizations.of(context);
    final missing = listing.missing;
    final busy = controller.busy.value;
    final failure = controller.failure.value;
    final needsDocuments =
        failure is ConflictFailure && failure.code == 'verification_required';

    Widget section(
      String title,
      Widget Function() page, [
      Set<MissingItem> needed = const {},
    ]) {
      final todo = missing.intersection(needed);
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          todo.isEmpty ? Icons.check_circle : Icons.radio_button_unchecked,
          color: todo.isEmpty ? Theme.of(context).colorScheme.secondary : null,
        ),
        title: Text(title),
        subtitle: todo.isEmpty
            ? null
            : Text(todo.map((item) => _missingText(l10n, item)).join(', ')),
        trailing: const Icon(Icons.chevron_right),
        onTap: busy ? null : () => _open(page()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.deleteListing,
            icon: const Icon(Icons.delete_outline),
            onPressed: busy ? null : () => _delete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            Text(
              listing.presentation.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(statusText(l10n, listing)),
            const SizedBox(height: Space.md),
            if (listing.status == ListingStatus.pending)
              Notice(l10n.pendingHelp),
            if (listing.moderationNotes case final notes? when notes.isNotEmpty)
              Notice(notes, isError: listing.status == ListingStatus.rejected),
            section(
              l10n.sectionPresentation,
              () => PresentationPage(controller),
              {MissingItem.title, MissingItem.description},
            ),
            section(l10n.sectionPlace, () => PlacePage(controller), {
              MissingItem.address,
              MissingItem.position,
            }),
            section(l10n.sectionPricing, () => PricingPage(controller), {
              MissingItem.price,
            }),
            section(l10n.sectionComfort, () => ComfortPage(controller)),
            section(l10n.sectionPhotos, () => PhotosPage(controller), {
              MissingItem.photos,
            }),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.panorama_photosphere_outlined),
              title: Text(l10n.tour),
              subtitle: Text(l10n.optional),
              trailing: const Icon(Icons.chevron_right),
              onTap: busy ? null : () => _openTour(listing.id),
            ),
            if (listing.status == ListingStatus.approved)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.listingVisible),
                value: listing.isActive,
                onChanged: busy
                    ? null
                    : (value) => controller.setActive(active: value),
              ),
            const SizedBox(height: Space.md),
            FormFailure(controller),
            if (needsDocuments)
              OutlinedButton(
                onPressed: () => _sendDocuments(),
                child: Text(l10n.verifyIdentity),
              ),
            const SizedBox(height: Space.md),
            if (listing.status == ListingStatus.draft ||
                listing.status == ListingStatus.rejected)
              SubmitButton(
                label: l10n.submitListing,
                busy: busy,
                onPressed: listing.canBeSubmitted ? controller.submit : null,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTour(String id) async {
    await Get.toNamed<void>(Routes.hostTour, arguments: id);
    await controller.refreshListing();
  }

  Future<void> _sendDocuments() async {
    await Get.toNamed<void>(Routes.hostVerification);
    controller.failure.value = null;
  }

  String _missingText(AppLocalizations l10n, MissingItem item) =>
      switch (item) {
        MissingItem.title => l10n.missingTitle,
        MissingItem.description => l10n.missingDescription,
        MissingItem.price => l10n.missingPrice,
        MissingItem.address => l10n.missingAddress,
        MissingItem.position => l10n.missingPosition,
        MissingItem.photos => l10n.missingPhotos,
      };
}

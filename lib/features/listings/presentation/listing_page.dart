import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/money.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../../messaging/domain/messaging_repository.dart';
import '../../messaging/presentation/contact_button.dart';
import '../../reviews/presentation/reviews_section.dart';
import '../domain/listing.dart';
import 'listing_search_controller.dart';

class ListingDetailPage extends GetView<ListingController> {
  const ListingDetailPage({super.key});

  Future<void> _reserve() async {
    final user = Get.find<SessionController>().user;
    if (user.value == null) await Get.toNamed<void>(Routes.login);
    if (user.value case final account? when !account.emailVerified) {
      await Get.toNamed<void>(Routes.verifyEmail);
    }
    if (user.value?.emailVerified ?? false) {
      await Get.toNamed<void>(Routes.reserve, arguments: controller.id);
      await controller.loadAvailability();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(actions: [FavoriteButton(controller.id)]),
    bottomNavigationBar: Obx(
      () => controller.listing.value is Loaded<Listing>
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.sm,
                ),
                child: FilledButton(
                  onPressed: _reserve,
                  child: Text(AppLocalizations.of(context).reserve),
                ),
              ),
            )
          : const SizedBox.shrink(),
    ),
    body: SafeArea(
      child: Obx(
        () => switch (controller.listing.value) {
          Loading() => const Center(child: CircularProgressIndicator()),
          LoadFailed(:final failure) => LoadFailedMessage(
            failure,
            onRetry: controller.load,
          ),
          Loaded(:final value) => _Details(value, controller),
        },
      ),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details(this.listing, this.controller);

  final Listing listing;
  final ListingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = Theme.of(context).textTheme;
    final summary = listing.summary;
    final rules = listing.houseRules?.trim() ?? '';
    return ListView(
      children: [
        _Gallery(listing.photoUrls),
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary.title, style: texts.headlineSmall),
              if (summary.hasTour) ...[
                const SizedBox(height: Space.sm),
                FilledButton.icon(
                  onPressed: () =>
                      Get.toNamed(Routes.tour, arguments: summary.id),
                  icon: const Icon(Icons.panorama_photosphere_outlined),
                  label: Text(l10n.visitTour),
                ),
                const SizedBox(height: Space.sm),
              ],
              const SizedBox(height: Space.xs),
              Text('${listing.roomTypeLabel} · ${summary.place}'),
              if (summary.rating case final rating?)
                Text(
                  l10n.ratingSummary(
                    rating.toStringAsFixed(1).replaceAll('.', ','),
                    summary.reviewCount,
                  ),
                ),
              const SizedBox(height: Space.md),
              Text(
                l10n.pricePerNight(money(summary.pricePerNight)),
                style: texts.titleLarge,
              ),
              if (listing.cleaningFee > 0)
                Text(l10n.cleaningFeeLine(money(listing.cleaningFee))),
              if (listing.securityDeposit > 0)
                Text(l10n.depositLine(money(listing.securityDeposit))),
              const SizedBox(height: Space.md),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final fact in [
                    summary.typeLabel,
                    l10n.guestCount(summary.maxGuests),
                    l10n.bedroomCount(summary.bedrooms),
                    l10n.bedCount(listing.beds),
                    l10n.bathroomCount(listing.bathrooms),
                  ])
                    Chip(label: Text(fact)),
                ],
              ),
              _Section(l10n.description, [Text(listing.description)]),
              if (listing.amenities.isNotEmpty)
                _Section(l10n.amenities, [
                  for (final amenity in listing.amenities)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.xs),
                      child: Row(
                        children: [
                          const Icon(Icons.check, size: 20),
                          const SizedBox(width: Space.sm),
                          Expanded(child: Text(amenity)),
                        ],
                      ),
                    ),
                ]),
              _Section(l10n.availability, [_Calendar(controller)]),
              _Section(l10n.rules, [
                if (listing.checkInTime case final time?)
                  Text(l10n.checkInLine(time)),
                if (listing.checkOutTime case final time?)
                  Text(l10n.checkOutLine(time)),
                Text(l10n.minimumNightsLine(listing.minimumNights)),
                Text(l10n.cancellationLine(listing.cancellationLabel)),
                if (rules.isNotEmpty) ...[
                  const SizedBox(height: Space.sm),
                  Text(rules),
                ],
              ]),
              if (summary.position case final position?)
                _Section(l10n.location, [
                  Text(l10n.approximateLocation),
                  const SizedBox(height: Space.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      height: 220,
                      child: AppMap(
                        center: LatLng(position.latitude, position.longitude),
                        interactive: false,
                        layers: [
                          CircleLayer(
                            circles: [
                              CircleMarker(
                                point: LatLng(
                                  position.latitude,
                                  position.longitude,
                                ),
                                radius: 900,
                                useRadiusInMeter: true,
                                color: const Color(0x330F4C81),
                                borderColor: const Color(0xFF0F4C81),
                                borderStrokeWidth: 2,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ReviewsSection(summary.id),
              ContactButton(
                label: l10n.writeToHost,
                open: () =>
                    Get.find<MessagingRepository>().openForListing(summary.id),
              ),
              if (listing.hostFirstName case final name?)
                _Section(l10n.host, [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      listing.hostIsVerified
                          ? Icons.verified_user_outlined
                          : Icons.person_outline,
                    ),
                    title: Text(name),
                    subtitle: listing.hostIsVerified
                        ? Text(l10n.hostVerified)
                        : null,
                  ),
                ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: Space.sm),
        ...children,
      ],
    ),
  );
}

class _Gallery extends StatefulWidget {
  const _Gallery(this.urls);

  final List<String> urls;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = widget.urls.length;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: count == 0
          ? const NetworkPhoto(null)
          : Stack(
              children: [
                PageView.builder(
                  itemCount: count,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (_, index) => NetworkPhoto(
                    widget.urls[index],
                    semanticLabel: l10n.photoPosition(index + 1, count),
                  ),
                ),
                Positioned(
                  right: Space.md,
                  bottom: Space.md,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        '${_index + 1} / $count',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Jours libres, en lecture seule. Les dates se choisissent en réservant.
class _Calendar extends StatelessWidget {
  const _Calendar(this.controller);

  final ListingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Obx(
      () => switch (controller.availability.value) {
        Loading() => const LinearProgressIndicator(),
        LoadFailed(:final failure) => TextButton(
          onPressed: controller.loadAvailability,
          child: Text('${failureText(l10n, failure)} ${l10n.retry}'),
        ),
        Loaded(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.availabilityHelp),
            CalendarDatePicker(
              initialDate: null,
              firstDate: value.from,
              lastDate: value.to.subtract(const Duration(days: 1)),
              selectableDayPredicate: (day) =>
                  !value.unavailableNights.contains(day),
              onDateChanged: (_) {},
            ),
          ],
        ),
      },
    );
  }
}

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
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/listing.dart';
import '../domain/search_filters.dart';
import 'filter_sheet.dart';
import 'listing_card.dart';
import 'listing_search_controller.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _controller = Get.find<ListingSearchController>();
  bool _map = false;

  Future<void> _openFilters() async {
    final filters = await showFilterSheet(
      context,
      _controller.filters.value,
      _controller.options.value,
    );
    if (filters != null) await _controller.search(filters);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.sm, 0),
          child: Row(
            children: [
              Expanded(child: _DestinationField(_controller)),
              Obx(() {
                final count = _controller.filters.value.activeCount;
                return IconButton(
                  tooltip: l10n.filters,
                  onPressed: _openFilters,
                  icon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.tune),
                  ),
                );
              }),
              IconButton(
                tooltip: _map ? l10n.showList : l10n.showMap,
                onPressed: () => setState(() => _map = !_map),
                icon: Icon(_map ? Icons.view_list : Icons.map_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        Expanded(
          child: Obx(
            () => switch (_controller.results.value) {
              Loading() => Semantics(
                label: l10n.loading,
                child: const _Skeletons(),
              ),
              LoadFailed(:final failure) => LoadFailedMessage(
                failure,
                onRetry: _controller.retry,
              ),
              Loaded(:final value) when value.items.isEmpty => StateMessage(
                icon: Icons.search_off,
                title: l10n.noResultsTitle,
                body: l10n.noResultsBody,
                actions: [
                  OutlinedButton(
                    onPressed: () => _controller.search(const SearchFilters()),
                    child: Text(l10n.clearAll),
                  ),
                ],
              ),
              Loaded(:final value) =>
                _map
                    ? _ResultsMap(value.items)
                    : _ResultsList(_controller, value),
            },
          ),
        ),
      ],
    );
  }
}

class _DestinationField extends StatelessWidget {
  const _DestinationField(this.controller);

  final ListingSearchController controller;

  void _search(String text) =>
      controller.search(controller.filters.value.withDestination(text));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Autocomplete<String>(
      optionsBuilder: (value) {
        final text = value.text.trim().toLowerCase();
        if (text.isEmpty) return const [];
        return (controller.options.value?.destinations ?? const <String>[])
            .where((place) => place.toLowerCase().contains(text))
            .take(5);
      },
      onSelected: _search,
      fieldViewBuilder: (context, text, focus, _) => TextField(
        key: const Key('destination'),
        controller: text,
        focusNode: focus,
        textInputAction: TextInputAction.search,
        onSubmitted: _search,
        decoration: InputDecoration(
          hintText: l10n.destinationHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ListenableBuilder(
            listenable: text,
            builder: (_, _) => text.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: l10n.clear,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      text.clear();
                      _search('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList(this.controller, this.page);

  final ListingSearchController controller;
  final ListingPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: controller.retry,
      child: NotificationListener<ScrollNotification>(
        onNotification: (scroll) {
          if (scroll.metrics.axis == Axis.vertical &&
              scroll.metrics.extentAfter < 600 &&
              controller.moreFailure.value == null) {
            controller.loadMore();
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.all(Space.md),
          itemCount: page.items.length + 2,
          separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
          itemBuilder: (context, index) {
            if (index == 0) return Text(l10n.resultCount(page.total));
            if (index <= page.items.length) {
              return ListingCard(page.items[index - 1]);
            }
            return Obx(() {
              final failure = controller.moreFailure.value;
              if (failure != null) {
                return TextButton(
                  onPressed: controller.loadMore,
                  child: Text('${failureText(l10n, failure)} ${l10n.retry}'),
                );
              }
              return controller.loadingMore.value
                  ? const Center(child: CircularProgressIndicator())
                  : const SizedBox.shrink();
            });
          },
        ),
      ),
    );
  }
}

class _ResultsMap extends StatelessWidget {
  const _ResultsMap(this.items);

  final List<ListingSummary> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    // Les positions étant arrondies, plusieurs logements partagent un point.
    final places = <MapPosition, List<ListingSummary>>{};
    for (final item in items) {
      if (item.position case final position?) {
        places.putIfAbsent(position, () => []).add(item);
      }
    }
    final first = places.keys.firstOrNull;
    return AppMap(
      center: first == null
          ? AppMap.abidjan
          : LatLng(first.latitude, first.longitude),
      zoom: 11,
      layers: [
        MarkerLayer(
          markers: [
            for (final MapEntry(key: place, value: group) in places.entries)
              Marker(
                point: LatLng(place.latitude, place.longitude),
                width: 132,
                height: 48,
                child: Center(
                  child: Material(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => group.length == 1
                          ? Get.toNamed(
                              Routes.listing,
                              arguments: group.single.id,
                            )
                          : _showGroup(context, group),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          group.length == 1
                              ? money(group.single.pricePerNight)
                              : l10n.resultCount(group.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  void _showGroup(BuildContext context, List<ListingSummary> group) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.all(Space.md),
          itemCount: group.length,
          separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
          itemBuilder: (_, index) => ListingCard(group[index]),
        ),
      );
}

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    Widget bar(double width) => Container(
      width: width,
      height: 14,
      margin: const EdgeInsets.only(top: Space.sm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
    );
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Space.md),
      itemCount: 3,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            bar(220),
            bar(140),
          ],
        ),
      ),
    );
  }
}

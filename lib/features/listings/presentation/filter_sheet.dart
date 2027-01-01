import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/listing.dart';
import '../domain/search_filters.dart';

Future<SearchFilters?> showFilterSheet(
  BuildContext context,
  SearchFilters filters,
  ListingOptions? options,
) => showModalBottomSheet<SearchFilters>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _FilterSheet(filters, options),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.filters, this.options);

  final SearchFilters filters;
  final ListingOptions? options;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late DateTimeRange? _dates = switch ((
    widget.filters.checkIn,
    widget.filters.checkOut,
  )) {
    (final start?, final end?) => DateTimeRange(start: start, end: end),
    _ => null,
  };
  late int _guests = widget.filters.guests;
  late String? _type = widget.filters.propertyType;
  late final _amenities = {...widget.filters.amenityIds};
  late ListingSort _sort = widget.filters.sort;
  late final _maxPrice = TextEditingController(
    text: widget.filters.maxPrice?.toString() ?? '',
  );

  @override
  void dispose() {
    _maxPrice.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _dates != null && !_dates!.start.isBefore(today)
          ? _dates
          : null,
    );
    // Le même jour pour l'arrivée et le départ ne fait aucune nuit.
    if (picked != null && picked.duration.inHours >= 20) {
      setState(() => _dates = picked);
    }
  }

  void _apply() => Navigator.pop(
    context,
    SearchFilters(
      destination: widget.filters.destination,
      checkIn: _dates?.start,
      checkOut: _dates?.end,
      guests: _guests,
      maxPrice: int.tryParse(_maxPrice.text),
      propertyType: _type,
      amenityIds: _amenities,
      sort: _sort,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final options = widget.options;
    final titles = Theme.of(context).textTheme.titleSmall;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              children: [
                ListTile(
                  key: const Key('dates'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: Text(l10n.filterDates),
                  subtitle: Text(
                    _dates == null
                        ? l10n.filterAnyDates
                        : '${dates.formatShortDate(_dates!.start)} – '
                              '${dates.formatShortDate(_dates!.end)}',
                  ),
                  trailing: _dates == null
                      ? null
                      : IconButton(
                          tooltip: l10n.clear,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _dates = null),
                        ),
                  onTap: _pickDates,
                ),
                CountField(
                  label: l10n.filterGuests,
                  value: _guests,
                  min: 1,
                  max: 20,
                  onChanged: (value) => setState(() => _guests = value),
                ),
                const SizedBox(height: Space.sm),
                TextField(
                  key: const Key('maxPrice'),
                  controller: _maxPrice,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(labelText: l10n.filterMaxPrice),
                ),
                const SizedBox(height: Space.md),
                DropdownButtonFormField<ListingSort>(
                  initialValue: _sort,
                  decoration: InputDecoration(labelText: l10n.filterSort),
                  items: [
                    for (final sort in ListingSort.values)
                      DropdownMenuItem(
                        value: sort,
                        child: Text(switch (sort) {
                          ListingSort.recommended => l10n.sortRecommended,
                          ListingSort.cheapest => l10n.sortCheapest,
                          ListingSort.dearest => l10n.sortDearest,
                        }),
                      ),
                  ],
                  onChanged: (value) => _sort = value!,
                ),
                if (options != null) ...[
                  const SizedBox(height: Space.md),
                  Text(l10n.filterType, style: titles),
                  Wrap(
                    spacing: Space.sm,
                    children: [
                      for (final type in options.propertyTypes)
                        ChoiceChip(
                          label: Text(type.label),
                          selected: _type == type.value,
                          onSelected: (selected) => setState(
                            () => _type = selected ? type.value : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  Text(l10n.amenities, style: titles),
                  Wrap(
                    spacing: Space.sm,
                    children: [
                      for (final amenity in options.amenities)
                        FilterChip(
                          label: Text(amenity.label),
                          selected: _amenities.contains(amenity.value),
                          onSelected: (selected) => setState(
                            () => selected
                                ? _amenities.add(amenity.value)
                                : _amenities.remove(amenity.value),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: Space.md),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(
                      context,
                      SearchFilters(destination: widget.filters.destination),
                    ),
                    child: Text(l10n.clearAll),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: Text(l10n.showResults),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CountField extends StatelessWidget {
  const CountField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          tooltip: '${l10n.decrease} : $label',
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        Semantics(
          liveRegion: true,
          child: SizedBox(
            width: 32,
            child: Text('$value', textAlign: TextAlign.center),
          ),
        ),
        IconButton(
          tooltip: '${l10n.increase} : $label',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

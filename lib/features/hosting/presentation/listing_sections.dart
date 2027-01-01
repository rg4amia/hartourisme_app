import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/credential_rules.dart';
import '../../auth/presentation/auth_form.dart';
import '../../listings/domain/listing.dart';
import '../../listings/presentation/filter_sheet.dart';
import '../domain/host_listing.dart';
import 'hosting_controllers.dart';

FieldError? _required(String value) =>
    value.trim().isEmpty ? FieldError.required : null;

FieldError? _optional(String value) => null;

/// Champs et bouton d'une section : enregistre, puis revient au sommaire.
abstract class _SectionState<T extends StatefulWidget> extends State<T> {
  final _formKey = GlobalKey<FormState>();
  final _texts = <TextEditingController>[];

  HostListingController get controller;

  HostListing get listing => controller.listing.value!;

  TextEditingController text(String value) {
    final created = TextEditingController(text: value);
    _texts.add(created);
    return created;
  }

  @override
  void dispose() {
    for (final text in _texts) {
      text.dispose();
    }
    super.dispose();
  }

  Future<void> save(ListingSection Function() section) async {
    if (!_formKey.currentState!.validate()) return;
    if (await controller.save(section()) && mounted) Navigator.pop(context);
  }

  Widget page(String title, List<Widget> fields, VoidCallback onSave) =>
      AuthFormPage(
        title: title,
        formKey: _formKey,
        children: [
          ...fields,
          FormFailure(controller),
          Obx(
            () => SubmitButton(
              label: AppLocalizations.of(context).save,
              busy: controller.busy.value,
              onPressed: onSave,
            ),
          ),
        ],
      );

  Widget field(
    String label,
    TextEditingController text,
    String serverField, {
    bool required = true,
    int maxLines = 1,
    String? helper,
  }) => AppTextField(
    key: Key(serverField),
    label: label,
    controller: text,
    rule: required ? _required : _optional,
    form: controller,
    serverField: serverField,
    helper: helper,
    maxLines: maxLines,
    capitalization: TextCapitalization.sentences,
  );

  Widget amount(
    String label,
    TextEditingController text,
    String serverField, {
    FieldError? Function(String) rule = _optional,
  }) => AppTextField(
    key: Key(serverField),
    label: label,
    controller: text,
    rule: rule,
    form: controller,
    serverField: serverField,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(8),
    ],
  );

  Widget choice(
    String label,
    List<Choice> choices,
    String? value,
    ValueChanged<String> onChanged, {
    Key? key,
  }) => DropdownButtonFormField<String>(
    key: key,
    isExpanded: true,
    initialValue: choices.any((choice) => choice.value == value) ? value : null,
    decoration: InputDecoration(labelText: label),
    validator: (value) =>
        value == null ? AppLocalizations.of(context).fieldRequired : null,
    items: [
      for (final choice in choices)
        DropdownMenuItem(value: choice.value, child: Text(choice.label)),
    ],
    onChanged: (value) => onChanged(value!),
  );
}

/// Sert aussi à créer l'annonce, sans la description.
class PresentationPage extends StatefulWidget {
  const PresentationPage(this.controller, {super.key});
  final HostListingController controller;

  @override
  State<PresentationPage> createState() => _PresentationPageState();
}

class _PresentationPageState extends _SectionState<PresentationPage> {
  @override
  HostListingController get controller => widget.controller;

  late final _saved = controller.listing.value?.presentation;
  late final _title = text(_saved?.title ?? '');
  late final _description = text(_saved?.description ?? '');
  late String? _propertyType = _saved?.propertyType;
  late String? _roomType = _saved?.roomType;

  Future<void> _submit() async {
    if (_saved != null) {
      return save(
        () => PresentationSection(
          title: _title.text,
          description: _description.text,
          propertyType: _propertyType!,
          roomType: _roomType!,
        ),
      );
    }
    if (!_formKey.currentState!.validate()) return;
    await controller.create(
      title: _title.text,
      propertyType: _propertyType!,
      roomType: _roomType!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = controller.options.value!;
    return page(_saved == null ? l10n.addListing : l10n.sectionPresentation, [
      field(l10n.listingTitle, _title, 'title', helper: l10n.listingTitleHelp),
      choice(
        l10n.filterType,
        // Les voitures se publient sur le site, pas dans l'application.
        [
          for (final type in options.propertyTypes)
            if (type.value != 'car' || _propertyType == 'car') type,
        ],
        _propertyType,
        (value) => _propertyType = value,
        key: const Key('property_type'),
      ),
      choice(
        l10n.roomType,
        options.roomTypes,
        _roomType,
        (value) => _roomType = value,
        key: const Key('room_type'),
      ),
      if (_saved != null)
        AppTextField(
          key: const Key('description'),
          label: l10n.description,
          controller: _description,
          rule: (value) =>
              value.trim().length < 20 ? FieldError.shortDescription : null,
          form: controller,
          serverField: 'description',
          maxLines: 6,
          capitalization: TextCapitalization.sentences,
        ),
    ], _submit);
  }
}

class PlacePage extends StatefulWidget {
  const PlacePage(this.controller, {super.key});
  final HostListingController controller;

  @override
  State<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends _SectionState<PlacePage> {
  @override
  HostListingController get controller => widget.controller;

  late final _saved = listing.place;
  late final _street = text(_saved.streetAddress);
  late final _district = text(_saved.district);
  late final _commune = text(_saved.commune);
  late final _city = text(_saved.city);
  late LatLng? _point = switch ((_saved.latitude, _saved.longitude)) {
    (final latitude?, final longitude?) => LatLng(latitude, longitude),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final point = _point;
    return page(
      l10n.sectionPlace,
      [
        field(l10n.city, _city, 'address.city'),
        field(l10n.commune, _commune, 'address.commune', required: false),
        field(l10n.district, _district, 'address.district', required: false),
        field(
          l10n.streetAddress,
          _street,
          'address.street_address',
          helper: l10n.addressPrivate,
        ),
        Text(point == null ? l10n.pinHelp : l10n.pinPlaced),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 320,
            child: AppMap(
              key: const Key('pinMap'),
              center: point ?? AppMap.abidjan,
              zoom: point == null ? 11 : 16,
              onTap: (value) => setState(() => _point = value),
              layers: [
                if (point != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.location_pin,
                          size: 44,
                          color: Color(0xFFB42318),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
      () => save(
        () => PlaceSection(
          streetAddress: _street.text,
          district: _district.text,
          commune: _commune.text,
          city: _city.text,
          latitude: _point?.latitude,
          longitude: _point?.longitude,
        ),
      ),
    );
  }
}

class PricingPage extends StatefulWidget {
  const PricingPage(this.controller, {super.key});
  final HostListingController controller;

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends _SectionState<PricingPage> {
  @override
  HostListingController get controller => widget.controller;

  late final _saved = listing.pricing;
  late final _price = text(_amountText(_saved.pricePerNight));
  late final _cleaning = text(_amountText(_saved.cleaningFee));
  late final _deposit = text(_amountText(_saved.securityDeposit));
  late int _guests = _saved.maxGuests;
  late int _bedrooms = _saved.bedrooms;
  late int _beds = _saved.beds;
  late int _bathrooms = _saved.bathrooms;
  late int _nights = _saved.minimumNights;

  static String _amountText(int amount) => amount == 0 ? '' : '$amount';

  static int _amount(TextEditingController text) =>
      int.tryParse(text.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return page(
      l10n.sectionPricing,
      [
        amount(
          l10n.priceField,
          _price,
          'price_per_night',
          rule: (value) =>
              (int.tryParse(value) ?? 0) < 1 ? FieldError.required : null,
        ),
        amount(l10n.cleaningFeeField, _cleaning, 'cleaning_fee'),
        amount(l10n.depositField, _deposit, 'security_deposit'),
        CountField(
          label: l10n.filterGuests,
          value: _guests,
          min: 1,
          max: 20,
          onChanged: (value) => setState(() => _guests = value),
        ),
        CountField(
          label: l10n.bedrooms,
          value: _bedrooms,
          min: 0,
          max: 20,
          onChanged: (value) => setState(() => _bedrooms = value),
        ),
        CountField(
          label: l10n.beds,
          value: _beds,
          min: 1,
          max: 30,
          onChanged: (value) => setState(() => _beds = value),
        ),
        CountField(
          label: l10n.bathrooms,
          value: _bathrooms,
          min: 1,
          max: 20,
          onChanged: (value) => setState(() => _bathrooms = value),
        ),
        CountField(
          label: l10n.minimumNights,
          value: _nights,
          min: 1,
          max: 365,
          onChanged: (value) => setState(() => _nights = value),
        ),
      ],
      () => save(
        () => PricingSection(
          maxGuests: _guests,
          bedrooms: _bedrooms,
          beds: _beds,
          bathrooms: _bathrooms,
          pricePerNight: _amount(_price),
          cleaningFee: _amount(_cleaning),
          securityDeposit: _amount(_deposit),
          minimumNights: _nights,
        ),
      ),
    );
  }
}

class ComfortPage extends StatefulWidget {
  const ComfortPage(this.controller, {super.key});
  final HostListingController controller;

  @override
  State<ComfortPage> createState() => _ComfortPageState();
}

class _ComfortPageState extends _SectionState<ComfortPage> {
  @override
  HostListingController get controller => widget.controller;

  late final _saved = listing.comfort;
  late final _rules = text(_saved.houseRules);
  late final _amenities = {..._saved.amenityIds};
  late String _cancellation = _saved.cancellationPolicy;
  late bool _instant = _saved.instantBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = controller.options.value!;
    return page(
      l10n.sectionComfort,
      [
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
        field(l10n.rules, _rules, 'house_rules', required: false, maxLines: 5),
        choice(
          l10n.cancellation,
          options.cancellationPolicies,
          _cancellation,
          (value) => _cancellation = value,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.instantBook),
          subtitle: Text(l10n.instantBookHelp),
          value: _instant,
          onChanged: (value) => setState(() => _instant = value),
        ),
      ],
      () => save(
        () => ComfortSection(
          // Un équipement retiré du catalogue serait refusé par le serveur.
          amenityIds: _amenities.intersection({
            for (final amenity in options.amenities) amenity.value,
          }),
          houseRules: _rules.text,
          cancellationPolicy: _cancellation,
          instantBook: _instant,
        ),
      ),
    );
  }
}

class PhotosPage extends StatelessWidget {
  const PhotosPage(this.controller, {super.key});

  final HostListingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sectionPhotos)),
      body: SafeArea(
        child: Obx(() {
          final photos = controller.listing.value!.photos;
          final waiting = controller.waitingPhotos.length;
          final busy = controller.busy.value;
          final full = photos.length + waiting >= HostListing.maxPhotos;
          return ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              Text(l10n.photosHelp),
              const SizedBox(height: Space.md),
              GridView.extent(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                maxCrossAxisExtent: 200,
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                children: [
                  for (final (index, photo) in photos.indexed)
                    _PhotoTile(controller, photo, index, photos.length),
                ],
              ),
              const SizedBox(height: Space.md),
              if (busy && waiting > 0) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: Space.sm),
                Text(l10n.sendingPhotos(waiting)),
              ],
              FormFailure(controller),
              if (!busy && waiting > 0) ...[
                const SizedBox(height: Space.sm),
                FilledButton(
                  onPressed: controller.sendPhotos,
                  child: Text(l10n.retryPhotos(waiting)),
                ),
                TextButton(
                  onPressed: controller.dropWaitingPhotos,
                  child: Text(l10n.cancel),
                ),
              ],
              const SizedBox(height: Space.md),
              OutlinedButton.icon(
                onPressed: busy || full
                    ? null
                    : () => controller.pickPhotos(camera: false),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.choosePhotos),
              ),
              const SizedBox(height: Space.sm),
              OutlinedButton.icon(
                onPressed: busy || full
                    ? null
                    : () => controller.pickPhotos(camera: true),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.takePhoto),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile(this.controller, this.photo, this.index, this.count);

  final HostListingController controller;
  final ListingPhoto photo;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(
            photo.thumbnailUrl,
            semanticLabel: l10n.photoPosition(index + 1, count),
          ),
          if (index == 0)
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: const EdgeInsets.all(Space.sm),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: Colors.black54,
                child: Text(
                  l10n.mainPhoto,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          Align(
            alignment: Alignment.topRight,
            child: PopupMenuButton<VoidCallback>(
              tooltip: l10n.photoActions,
              icon: const CircleAvatar(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
                radius: 16,
                child: Icon(Icons.more_horiz, size: 20),
              ),
              enabled: !controller.busy.value,
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (index > 0)
                  PopupMenuItem(
                    value: () => controller.makeMain(photo),
                    child: Text(l10n.makeMainPhoto),
                  ),
                PopupMenuItem(
                  value: () => controller.deletePhoto(photo),
                  child: Text(l10n.delete),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

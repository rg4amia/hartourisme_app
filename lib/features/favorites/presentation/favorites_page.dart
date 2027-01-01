import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../listings/presentation/listing_card.dart';
import 'favorites_controller.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final _favorites = Get.find<FavoritesController>();

  @override
  void initState() {
    super.initState();
    _favorites.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: SafeArea(
        child: Obx(
          () => switch (_favorites.items.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => LoadFailedMessage(
              failure,
              onRetry: _favorites.load,
            ),
            Loaded(:final value) when value.isEmpty => StateMessage(
              icon: Icons.favorite_border,
              title: l10n.noFavoritesTitle,
              body: l10n.noFavoritesBody,
              actions: const [],
            ),
            Loaded(:final value) => ListView(
              padding: const EdgeInsets.all(Space.md),
              children: [for (final listing in value) ListingCard(listing)],
            ),
          },
        ),
      ),
    );
  }
}

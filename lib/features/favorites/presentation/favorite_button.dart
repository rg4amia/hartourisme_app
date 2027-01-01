import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import 'favorites_controller.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.listingId, {super.key});

  final String listingId;

  Future<void> _toggle(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = Get.find<SessionController>().user;
    if (user.value == null) await Get.toNamed<void>(Routes.login);
    if (user.value case final account? when !account.emailVerified) {
      await Get.toNamed<void>(Routes.verifyEmail);
    }
    if (!(user.value?.emailVerified ?? false)) return;
    if (!await Get.find<FavoritesController>().toggle(listingId)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.favoriteFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favorites = Get.find<FavoritesController>();
    return Obx(() {
      final saved = favorites.ids.contains(listingId);
      return IconButton(
        tooltip: saved ? l10n.removeFavorite : l10n.addFavorite,
        icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
        onPressed: () => _toggle(context),
      );
    });
  }
}

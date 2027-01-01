import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import 'session_controller.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = Get.find<SessionController>();
    return Obx(() {
      final user = session.user.value;
      if (user == null) {
        return StateMessage(
          icon: Icons.person_outline,
          title: l10n.profileGuestTitle,
          body: l10n.profileGuestBody,
          actions: [
            FilledButton(
              onPressed: () => Get.toNamed(Routes.login),
              child: Text(l10n.login),
            ),
            OutlinedButton(
              onPressed: () => Get.toNamed(Routes.register),
              child: Text(l10n.register),
            ),
          ],
        );
      }
      return ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          Text(user.fullName, style: theme.textTheme.headlineSmall),
          Text(user.isHost ? l10n.roleHost : l10n.roleGuest),
          const SizedBox(height: Space.lg),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              user.emailVerified
                  ? Icons.verified_outlined
                  : Icons.mark_email_unread_outlined,
            ),
            title: Text(user.email),
            subtitle: Text(
              user.emailVerified ? l10n.emailVerified : l10n.emailUnverified,
            ),
            trailing: user.emailVerified
                ? null
                : const Icon(Icons.chevron_right),
            onTap: user.emailVerified
                ? null
                : () => Get.toNamed(Routes.verifyEmail),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: user.emailVerified,
            leading: const Icon(Icons.home_work_outlined),
            title: Text(user.isHost ? l10n.myListings : l10n.becomeHost),
            subtitle: user.emailVerified ? null : Text(l10n.confirmEmailFirst),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.toNamed(Routes.hostListings),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: user.emailVerified,
            leading: const Icon(Icons.favorite_border),
            title: Text(l10n.favorites),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.toNamed<void>(Routes.favorites),
          ),
          if (user.isHost)
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: user.emailVerified,
              leading: const Icon(Icons.event_available_outlined),
              title: Text(l10n.receivedBookings),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed<void>(Routes.hostBookings),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: user.emailVerified,
            leading: const Icon(Icons.badge_outlined),
            title: Text(l10n.verifyIdentity),
            subtitle: Text(switch (user.hostVerification) {
              'approved' => l10n.identityApproved,
              'pending' => l10n.identityPending,
              'rejected' => l10n.identityRejected,
              _ => l10n.identityNotSent,
            }),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.toNamed(Routes.hostVerification),
          ),
          const SizedBox(height: Space.lg),
          OutlinedButton(
            onPressed: session.loggingOut.value ? null : session.logOut,
            child: Text(l10n.logout),
          ),
        ],
      );
    });
  }
}

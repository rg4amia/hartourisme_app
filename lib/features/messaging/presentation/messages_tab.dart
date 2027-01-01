import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/conversation.dart';
import 'messaging_controllers.dart';

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  Future<void> _open(Conversation conversation) async {
    await Get.toNamed<void>(
      Routes.conversation,
      arguments: (
        id: conversation.id,
        title: conversation.counterpartName,
        unlocked: conversation.contactsUnlocked,
      ),
    );
    await Get.find<ConversationListController>().reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = Get.find<SessionController>().user;
    final list = Get.find<ConversationListController>();
    return Obx(() {
      final account = user.value;
      if (account == null || !account.emailVerified) {
        return StateMessage(
          icon: Icons.chat_bubble_outline,
          title: l10n.messagesGuestTitle,
          body: account == null
              ? l10n.messagesGuestBody
              : l10n.confirmEmailFirst,
          actions: [
            FilledButton(
              onPressed: () => Get.toNamed<void>(
                account == null ? Routes.login : Routes.verifyEmail,
              ),
              child: Text(account == null ? l10n.login : l10n.confirmEmail),
            ),
          ],
        );
      }
      if (!list.opened.value) return const SizedBox.shrink();
      return switch (list.items.value) {
        Loading() => const Center(child: CircularProgressIndicator()),
        LoadFailed(:final failure) => LoadFailedMessage(
          failure,
          onRetry: list.retry,
        ),
        Loaded(:final value) when value.isEmpty => StateMessage(
          icon: Icons.chat_bubble_outline,
          title: l10n.noMessagesTitle,
          body: l10n.noMessagesBody,
          actions: [
            OutlinedButton(onPressed: list.retry, child: Text(l10n.refresh)),
          ],
        ),
        Loaded(:final value) => RefreshIndicator(
          onRefresh: list.show,
          child: ListView(
            padding: const EdgeInsets.all(Space.md),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final conversation in value)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: Space.sm,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox.square(
                      dimension: 56,
                      child: NetworkPhoto(conversation.thumbnailUrl),
                    ),
                  ),
                  title: Text(
                    '${conversation.counterpartName} · '
                    '${conversation.listingTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    conversation.lastMessage?.body ?? l10n.startConversation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: conversation.unread > 0
                      ? Badge.count(count: conversation.unread)
                      : const Icon(Icons.chevron_right),
                  onTap: () => _open(conversation),
                ),
            ],
          ),
        ),
      };
    });
  }
}

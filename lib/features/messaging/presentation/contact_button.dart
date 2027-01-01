import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/routing/routes.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/conversation.dart';

/// Ouvre un fil, en passant par la connexion si nécessaire.
class ContactButton extends StatefulWidget {
  const ContactButton({super.key, required this.label, required this.open});

  final String label;
  final Future<Result<Conversation>> Function() open;

  @override
  State<ContactButton> createState() => _ContactButtonState();
}

class _ContactButtonState extends State<ContactButton> {
  bool _busy = false;

  Future<void> _tap() async {
    final user = Get.find<SessionController>().user;
    if (user.value == null) await Get.toNamed<void>(Routes.login);
    if (user.value case final account? when !account.emailVerified) {
      await Get.toNamed<void>(Routes.verifyEmail);
    }
    if (!(user.value?.emailVerified ?? false) || !mounted) return;

    setState(() => _busy = true);
    final result = await widget.open();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success(:final value):
        await Get.toNamed<void>(
          Routes.conversation,
          arguments: (
            id: value.id,
            title: value.counterpartName,
            unlocked: value.contactsUnlocked,
          ),
        );
      case Failed(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _tap,
    icon: const Icon(Icons.chat_bubble_outline),
    label: Text(widget.label),
  );
}

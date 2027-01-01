import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/notice.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/conversation.dart';
import 'messaging_controllers.dart';

typedef ConversationArguments = ({String id, String? title, bool? unlocked});

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _controller = Get.find<ConversationController>();
  final _arguments = Get.arguments as ConversationArguments;
  final _text = TextEditingController();

  Future<void> _send() async {
    // Le texte reste en place si l'envoi échoue.
    if (await _controller.send(_text.text)) _text.clear();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_arguments.title ?? l10n.conversation)),
      body: SafeArea(
        child: Column(
          children: [
            if (_arguments.unlocked == false)
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Notice(l10n.contactsMasked),
              ),
            Expanded(
              child: Obx(
                () => switch (_controller.messages.value) {
                  Loading() => const Center(child: CircularProgressIndicator()),
                  LoadFailed(:final failure) => LoadFailedMessage(
                    failure,
                    onRetry: _controller.refreshMessages,
                  ),
                  Loaded(:final value) => ListView.builder(
                    // Le dernier message reste en vue, près du clavier.
                    reverse: true,
                    padding: const EdgeInsets.all(Space.md),
                    itemCount: value.length,
                    itemBuilder: (_, index) =>
                        _Bubble(value[value.length - 1 - index]),
                  ),
                },
              ),
            ),
            Obx(() {
              final failure = _controller.failure.value;
              return failure == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.md),
                      child: Notice(failureText(l10n, failure), isError: true),
                    );
            }),
            Padding(
              padding: const EdgeInsets.all(Space.sm),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.yourMessage,
                        counterText: '',
                      ),
                    ),
                  ),
                  Obx(
                    () => IconButton(
                      tooltip: l10n.send,
                      icon: const Icon(Icons.send),
                      onPressed: _controller.busy.value ? null : _send,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final Message message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final time = DateFormat('d MMM, HH:mm', 'fr').format(message.sentAt);
    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: Space.sm),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .8,
        ),
        decoration: BoxDecoration(
          color: message.isMine
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.body),
            const SizedBox(height: Space.xs),
            Text(
              message.isMine && message.isRead ? '$time · ${l10n.read}' : time,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

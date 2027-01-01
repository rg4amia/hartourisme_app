import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../error/failure.dart';
import 'failure_text.dart';
import 'state_message.dart';

/// Contenu d'un écran qui vient du serveur.
sealed class LoadState<T> {
  const LoadState();
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.value);
  final T value;
}

final class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.failure);
  final Failure failure;
}

class LoadFailedMessage extends StatelessWidget {
  const LoadFailedMessage(this.failure, {super.key, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = failure is NetworkFailure;
    return StateMessage(
      icon: offline ? Icons.wifi_off : Icons.error_outline,
      title: offline ? l10n.offlineTitle : l10n.loadFailedTitle,
      body: failureText(l10n, failure),
      actions: [FilledButton(onPressed: onRetry, child: Text(l10n.retry))],
    );
  }
}

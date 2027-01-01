import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/review_repository.dart';

/// Rend `true` une fois l'avis publié.
Future<bool> showReviewDialog(BuildContext context, String bookingId) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _ReviewDialog(bookingId),
    ) ??
    false;

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog(this.bookingId);

  final String bookingId;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  static const minLength = 10;

  final _comment = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await Get.find<ReviewRepository>().publish(
      widget.bookingId,
      rating: _rating,
      comment: _comment.text.trim(),
    );
    if (!mounted) return;
    switch (result) {
      case Success():
        Navigator.pop(context, true);
      case Failed(:final failure):
        setState(() {
          _busy = false;
          _error = failureText(l10n, failure);
        });
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.leaveReview),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: l10n.starCount(star),
                    isSelected: star <= _rating,
                    icon: const Icon(Icons.star_border),
                    selectedIcon: const Icon(Icons.star),
                    onPressed: () => setState(() => _rating = star),
                  ),
              ],
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _comment,
              minLines: 3,
              maxLines: 6,
              maxLength: 1500,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.yourReview,
                helperText: l10n.minimumCharacters(minLength),
              ),
            ),
            if (_error case final error?) Notice(error, isError: true),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        SubmitButton(
          label: l10n.publish,
          busy: _busy,
          onPressed: _rating == 0 || _comment.text.trim().length < minLength
              ? null
              : _publish,
        ),
      ],
    );
  }
}

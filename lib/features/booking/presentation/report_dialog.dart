import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Rend le motif et la description, ou `null`.
class ReportDialog extends StatefulWidget {
  const ReportDialog({super.key});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _description = TextEditingController();
  String _reason = 'listing_mismatch';

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reasons = {
      'listing_mismatch': l10n.reasonListing,
      'access': l10n.reasonAccess,
      'payment': l10n.reasonPayment,
      'behaviour': l10n.reasonBehaviour,
      'other': l10n.reasonOther,
    };
    return AlertDialog(
      title: Text(l10n.reportProblem),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _reason,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.reportReason),
              items: [
                for (final MapEntry(:key, :value) in reasons.entries)
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (value) => _reason = value ?? _reason,
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.reportDetails,
                helperText: l10n.minimumCharacters(10),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _description.text.trim().length < 10
              ? null
              : () =>
                    Navigator.pop(context, (_reason, _description.text.trim())),
          child: Text(l10n.send),
        ),
      ],
    );
  }
}

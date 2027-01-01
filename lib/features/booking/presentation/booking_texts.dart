import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/money.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';

String stayDates(AppLocalizations l10n, DateTime from, DateTime to) {
  final format = DateFormat('d MMM y', 'fr');
  return l10n.stayDates(format.format(from), format.format(to));
}

String deadlineText(DateTime limit) =>
    DateFormat("d MMM 'à' HH:mm", 'fr').format(limit);

String bookingStatusText(AppLocalizations l10n, Booking booking) =>
    switch (booking.status) {
      BookingStatus.pendingApproval => l10n.bookingPendingApproval,
      BookingStatus.pendingPayment => l10n.bookingPendingPayment,
      BookingStatus.paidAwaitingHost => l10n.bookingPaidAwaitingHost,
      BookingStatus.confirmed => l10n.bookingConfirmed,
      BookingStatus.completed => l10n.bookingCompleted,
      BookingStatus.cancelled => l10n.bookingCancelled,
      BookingStatus.expired => l10n.bookingExpired,
    };

class PriceLine extends StatelessWidget {
  const PriceLine(this.label, this.amount, {super.key, this.strong = false});

  final String label;
  final int amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? Theme.of(context).textTheme.titleMedium : null;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label, style: style)),
            const SizedBox(width: Space.md),
            Text(money(amount), style: style),
          ],
        ),
      ),
    );
  }
}

/// Ce qui se paie maintenant, et ce qui se règle à l'hôte.
class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.nights,
    required this.subtotal,
    required this.cleaningFee,
    required this.optionsTotal,
    required this.total,
    required this.deposit,
    required this.balance,
    this.securityDeposit = 0,
  });

  final int nights;
  final int subtotal;
  final int cleaningFee;
  final int optionsTotal;
  final int total;
  final int deposit;
  final int balance;
  final int securityDeposit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PriceLine(l10n.nightCount(nights), subtotal),
        if (cleaningFee > 0) PriceLine(l10n.cleaningFee, cleaningFee),
        if (optionsTotal > 0) PriceLine(l10n.optionsTotal, optionsTotal),
        const Divider(),
        PriceLine(l10n.totalPrice, total, strong: true),
        PriceLine(l10n.depositNow, deposit),
        PriceLine(l10n.balanceToHost, balance),
        if (securityDeposit > 0) ...[
          PriceLine(l10n.securityDeposit, securityDeposit),
          Text(
            l10n.securityDepositHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

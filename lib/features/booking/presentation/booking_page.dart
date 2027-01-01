import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/money.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../messaging/domain/messaging_repository.dart';
import '../../messaging/presentation/contact_button.dart';
import '../../reviews/presentation/review_dialog.dart';
import '../domain/booking.dart';
import 'booking_controllers.dart';
import 'booking_texts.dart';
import 'report_dialog.dart';

class BookingDetailPage extends GetView<BookingController> {
  const BookingDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.booking)),
      body: SafeArea(
        child: Obx(
          () => switch (controller.booking.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => LoadFailedMessage(
              failure,
              onRetry: controller.load,
            ),
            Loaded(:final value) => RefreshIndicator(
              onRefresh: controller.reload,
              child: _details(context, l10n, value),
            ),
          },
        ),
      ),
    );
  }

  Widget _details(BuildContext context, AppLocalizations l10n, Booking stay) {
    final texts = Theme.of(context).textTheme;
    final busy = controller.busy.value;
    final failure = controller.failure.value;
    final place = [?stay.streetAddress, ?stay.city].join(', ');
    const gap = SizedBox(height: Space.md);
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Text(stay.listingTitle, style: texts.headlineSmall),
        const SizedBox(height: Space.xs),
        Text(bookingStatusText(l10n, stay), style: texts.titleMedium),
        gap,
        Text(stayDates(l10n, stay.checkIn, stay.checkOut)),
        Text(l10n.guestCount(stay.guests)),
        if (place.isNotEmpty) Text(place),
        if (!stay.viewerIsGuest)
          if (stay.guestFirstName case final name?) Text(l10n.guestName(name)),
        if (stay.specialRequests case final message?) ...[
          gap,
          Text(l10n.messageToHost, style: texts.titleSmall),
          Text(message),
        ],
        if (_explanation(l10n, stay) case final text?) ...[gap, Text(text)],
        if (stay.refundPending) ...[
          gap,
          Notice(l10n.refundPending, isError: true),
        ],
        gap,
        PriceSummary(
          nights: stay.nights,
          subtotal: stay.subtotal,
          cleaningFee: stay.cleaningFee,
          optionsTotal: stay.optionsTotal,
          total: stay.total,
          deposit: stay.deposit,
          balance: stay.balance,
        ),
        if (controller.checking.value) ...[
          gap,
          const LinearProgressIndicator(),
          const SizedBox(height: Space.sm),
          Semantics(liveRegion: true, child: Text(l10n.checkingPayment)),
        ],
        if (failure != null) ...[
          gap,
          Notice(failureText(l10n, failure), isError: true),
        ],
        if (controller.linkFailed.value) ...[
          gap,
          Notice(l10n.linkFailed, isError: true),
        ],
        gap,
        if (stay.canPay) ...[
          SubmitButton(
            label: l10n.payDeposit(money(stay.deposit)),
            busy: busy,
            onPressed: controller.pay,
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton(
            onPressed: busy || controller.checking.value
                ? null
                : controller.checkPayment,
            child: Text(l10n.checkPayment),
          ),
        ],
        if (stay.needsHostReply) ...[
          SubmitButton(
            label: l10n.acceptRequest,
            busy: busy,
            onPressed: controller.accept,
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton(
            onPressed: busy ? null : () => _reject(context, l10n),
            child: Text(l10n.rejectRequest),
          ),
        ],
        if (stay.canReview) ...[
          FilledButton.icon(
            onPressed: () async {
              if (await showReviewDialog(context, stay.id)) {
                await controller.reload();
              }
            },
            icon: const Icon(Icons.star_border),
            label: Text(l10n.leaveReview),
          ),
          const SizedBox(height: Space.sm),
        ],
        ContactButton(
          label: stay.viewerIsGuest ? l10n.writeToHost : l10n.writeToGuest,
          open: () => Get.find<MessagingRepository>().openForBooking(stay.id),
        ),
        const SizedBox(height: Space.sm),
        if (stay.isPaid)
          TextButton(
            onPressed: busy ? null : () => _report(context, l10n),
            child: Text(l10n.reportProblem),
          ),
        if (stay.viewerIsGuest && stay.isPaid)
          OutlinedButton.icon(
            onPressed: busy ? null : controller.openReceipt,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l10n.openReceipt),
          ),
        if (stay.canWithdraw)
          TextButton(
            onPressed: busy ? null : () => _withdraw(context, l10n),
            child: Text(l10n.withdrawRequest),
          ),
      ],
    );
  }

  Future<void> _report(BuildContext context, AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final report = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const ReportDialog(),
    );
    if (report == null) return;
    if (await controller.report(report.$1, report.$2)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSent)));
    }
  }

  String? _explanation(AppLocalizations l10n, Booking stay) {
    final limit = stay.expiresAt == null ? '' : deadlineText(stay.expiresAt!);
    return switch (stay.status) {
      BookingStatus.pendingApproval when stay.viewerIsGuest =>
        l10n.hostReplyBefore(limit),
      BookingStatus.pendingApproval => l10n.replyBefore(limit),
      BookingStatus.pendingPayment when stay.viewerIsGuest => l10n.payBefore(
        limit,
      ),
      BookingStatus.pendingPayment => l10n.guestPaysBefore(limit),
      BookingStatus.confirmed when stay.viewerIsGuest => l10n.confirmedHelp(
        money(stay.balance),
      ),
      BookingStatus.confirmed => l10n.confirmedHostHelp(money(stay.balance)),
      BookingStatus.expired when stay.viewerIsGuest => l10n.expiredHelp,
      _ => null,
    };
  }

  Future<void> _withdraw(BuildContext context, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.withdrawTitle),
        content: Text(l10n.withdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepBooking),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.withdrawRequest),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await controller.withdraw();
  }

  Future<void> _reject(BuildContext context, AppLocalizations l10n) async {
    var reason = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rejectTitle),
        content: TextField(
          onChanged: (value) => reason = value.trim(),
          maxLength: 500,
          decoration: InputDecoration(labelText: l10n.rejectReason),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepBooking),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.rejectRequest),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await controller.reject(reason);
  }
}

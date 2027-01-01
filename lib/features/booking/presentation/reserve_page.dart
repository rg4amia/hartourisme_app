import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/money.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../listings/domain/listing.dart';
import '../domain/booking.dart';
import 'booking_controllers.dart';
import 'booking_texts.dart';

class ReservePage extends StatefulWidget {
  const ReservePage({super.key});

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  final _controller = Get.find<ReserveController>();
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickDates(Availability availability) async {
    final l10n = AppLocalizations.of(context);
    final nights = availability.unavailableNights;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: availability.from,
      lastDate: availability.to,
      initialDateRange: switch (_controller.dates.value) {
        (final from, final to) => DateTimeRange(start: from, end: to),
        null => null,
      },
      selectableDayPredicate: (day, start, end) =>
          canPickDay(day, start, end, nights),
      helpText: l10n.chooseDates,
    );
    if (picked == null || !mounted) return;
    final from = DateUtils.dateOnly(picked.start);
    final to = DateUtils.dateOnly(picked.end);
    if (from == to || !nightsAreFree(from, to, nights)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.datesNotFree)));
      return;
    }
    _controller.pickDates(from, to);
  }

  Future<void> _submit() async {
    final booking = await _controller.submit(_message.text);
    if (booking != null) {
      await Get.offNamed<void>(Routes.booking, arguments: booking.id);
    } else if (_controller.failure.value case ConflictFailure(
      code: 'price_changed',
    )) {
      final changed = _controller.failure.value;
      await _controller.refreshQuote();
      _controller.failure.value = changed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reserve)),
      body: SafeArea(
        child: Obx(
          () => switch (_controller.data.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => LoadFailedMessage(
              failure,
              onRetry: _controller.load,
            ),
            Loaded(value: (final listing, final availability)) => _form(
              l10n,
              listing,
              availability,
            ),
          },
        ),
      ),
    );
  }

  Widget _form(
    AppLocalizations l10n,
    Listing listing,
    Availability availability,
  ) {
    final texts = Theme.of(context).textTheme;
    final dates = _controller.dates.value;
    final guests = _controller.guests.value;
    final busy = _controller.busy.value;
    final failure = _controller.failure.value;
    final quote = _controller.quote.value;
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Text(listing.summary.title, style: texts.headlineSmall),
        const SizedBox(height: Space.md),
        OutlinedButton.icon(
          onPressed: busy ? null : () => _pickDates(availability),
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(
            dates == null
                ? l10n.chooseDates
                : stayDates(l10n, dates.$1, dates.$2),
          ),
        ),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            Expanded(child: Text(l10n.guestCount(guests))),
            IconButton(
              tooltip: l10n.fewerGuests,
              onPressed: busy || guests <= 1
                  ? null
                  : () => _controller.setGuests(guests - 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              tooltip: l10n.moreGuests,
              onPressed: busy || guests >= listing.summary.maxGuests
                  ? null
                  : () => _controller.setGuests(guests + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        switch (quote) {
          null => Text(l10n.priceAfterDates),
          Loading() => const Padding(
            padding: EdgeInsets.all(Space.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
          LoadFailed(:final failure) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Notice(failureText(l10n, failure), isError: true),
              TextButton(
                onPressed: _controller.refreshQuote,
                child: Text(l10n.retry),
              ),
            ],
          ),
          Loaded(:final value) => _quote(l10n, texts, value, busy),
        },
        if (failure != null) ...[
          const SizedBox(height: Space.md),
          Notice(failureText(l10n, failure), isError: true),
        ],
      ],
    );
  }

  Widget _quote(
    AppLocalizations l10n,
    TextTheme texts,
    Quote quote,
    bool busy,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final option in quote.options)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: option.isRequired || _controller.optionIds.contains(option.id),
          onChanged: option.isRequired || busy
              ? null
              : (chosen) =>
                    _controller.toggleOption(option.id, chosen ?? false),
          title: Text(option.name),
          subtitle: Text(_optionPrice(l10n, option)),
        ),
      const SizedBox(height: Space.md),
      PriceSummary(
        nights: quote.nights,
        subtotal: quote.subtotal,
        cleaningFee: quote.cleaningFee,
        optionsTotal: quote.optionsTotal,
        total: quote.total,
        deposit: quote.deposit,
        balance: quote.balance,
        securityDeposit: quote.securityDeposit,
      ),
      if (quote.cancellationLabel case final label?)
        Text(l10n.cancellationLine(label)),
      const SizedBox(height: Space.md),
      TextField(
        controller: _message,
        maxLength: 1000,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(labelText: l10n.messageToHost),
      ),
      Text(quote.instantBook ? l10n.instantHelp : l10n.approvalHelp),
      const SizedBox(height: Space.md),
      SubmitButton(
        label: quote.instantBook ? l10n.continueToPayment : l10n.sendRequest,
        busy: busy,
        onPressed: _submit,
      ),
    ],
  );

  String _optionPrice(AppLocalizations l10n, QuoteOption option) {
    final price = money(option.unitAmount);
    return switch (option.pricingMode) {
      'included' => l10n.optionIncluded,
      'per_night' => l10n.optionPerNight(price),
      'per_guest' => l10n.optionPerGuest(price),
      'per_guest_per_night' => l10n.optionPerGuestPerNight(price),
      _ => l10n.optionPerStay(price),
    };
  }
}

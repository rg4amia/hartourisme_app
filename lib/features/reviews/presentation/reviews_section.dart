import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/error/result.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/review.dart';
import '../domain/review_repository.dart';

/// Avis d'une annonce. Rien n'est affiché sans avis ni sans réseau : la fiche
/// reste lisible.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection(this.listingId, {super.key});

  final String listingId;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  late final Future<Result<List<Review>>> _reviews =
      Get.find<ReviewRepository>().forListing(widget.listingId);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _reviews,
    builder: (context, snapshot) {
      final reviews = switch (snapshot.data) {
        Success(:final value) => value,
        _ => const <Review>[],
      };
      if (reviews.isEmpty) return const SizedBox.shrink();
      final l10n = AppLocalizations.of(context);
      final texts = Theme.of(context).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Space.lg),
          Semantics(
            header: true,
            child: Text(l10n.reviews, style: texts.titleLarge),
          ),
          for (final review in reviews) ...[
            const SizedBox(height: Space.md),
            Text(
              [
                review.authorName,
                l10n.starCount(review.rating),
                if (review.publishedOn case final day?)
                  DateFormat.yMMMM('fr').format(day),
              ].join(' · '),
              style: texts.titleSmall,
            ),
            const SizedBox(height: Space.xs),
            Text(review.comment),
          ],
        ],
      );
    },
  );
}

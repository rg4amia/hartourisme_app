class Review {
  const Review({
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.publishedOn,
  });

  final String authorName;
  final int rating;
  final String comment;
  final DateTime? publishedOn;
}

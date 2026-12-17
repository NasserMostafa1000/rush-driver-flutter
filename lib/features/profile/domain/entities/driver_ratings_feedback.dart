class RatingBucket {
  const RatingBucket({required this.stars, required this.count});
  final int stars;
  final int count;
}

class AppreciationTag {
  const AppreciationTag({required this.label, required this.count});
  final String label;
  final int count;
}

class RatingFeedbackItem {
  const RatingFeedbackItem({
    required this.orderId,
    required this.customerName,
    required this.rating,
    this.comment,
    this.createdAt,
    this.verifiedDelivery = true,
  });

  final String orderId;
  final String customerName;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final bool verifiedDelivery;
}

class DriverRatingsFeedback {
  DriverRatingsFeedback({
    this.average,
    required this.count,
    required this.distribution,
    required this.appreciation,
    required this.recent,
    this.tip,
  });

  final double? average;
  final int count;
  final List<RatingBucket> distribution;
  final List<AppreciationTag> appreciation;
  final List<RatingFeedbackItem> recent;
  final String? tip;
}

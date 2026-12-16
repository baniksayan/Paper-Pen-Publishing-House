/// Genuine verified testimonial from a reader (never fabricated).
class CommunityTestimonial {
  /// Creates a [CommunityTestimonial].
  const CommunityTestimonial({
    required this.readerName,
    required this.city,
    required this.quote,
    this.fairVisited,
  });

  final String readerName;
  final String city;
  final String quote;
  final String? fairVisited;
}

/// Authentic community pillar or book fair story highlight.
class CommunityHighlight {
  /// Creates a [CommunityHighlight].
  const CommunityHighlight({
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String title;
  final String subtitle;
  final String body;
}

/// Frequently asked question and transparent reader answer.
class FaqItem {
  /// Creates a [FaqItem].
  const FaqItem({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;
}

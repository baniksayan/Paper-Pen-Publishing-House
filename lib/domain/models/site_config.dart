/// Top-level brand configuration and verified contact/founder metadata.
class SiteConfig {
  /// Creates a [SiteConfig].
  const SiteConfig({
    required this.brandName,
    required this.founder,
    required this.founderRole,
    required this.founderStory,
    this.founderInstagramUrl,
    this.founderInstagramHandle,
    required this.coFounder,
    required this.establishedYear,
    required this.phoneDisplay,
    required this.whatsappDigits,
    required this.email,
    required this.operatingRegion,
    required this.primaryFairs,
    required this.hasPermanentPhysicalStore,
    required this.onlineCheckoutEnabled,
    required this.publishingStartingPriceInr,
    this.instagramUrl,
    this.instagramHandle,
    this.facebookUrl,
    this.facebookPageName,
  });

  final String brandName;
  final String founder;
  final String founderRole;
  final String founderStory;
  final String? founderInstagramUrl;
  final String? founderInstagramHandle;
  final String coFounder;
  final int establishedYear;
  final String phoneDisplay;
  final String whatsappDigits;
  final String email;
  final String operatingRegion;
  final List<String> primaryFairs;
  final bool hasPermanentPhysicalStore;
  final bool onlineCheckoutEnabled;
  final int publishingStartingPriceInr;
  final String? instagramUrl;
  final String? instagramHandle;
  final String? facebookUrl;
  final String? facebookPageName;

  /// Whether an official Instagram URL has been confirmed.
  bool get hasConfirmedInstagram =>
      instagramUrl != null && instagramUrl!.trim().isNotEmpty;

  /// Whether founder's Instagram URL is configured.
  bool get hasConfirmedFounderInstagram =>
      founderInstagramUrl != null && founderInstagramUrl!.trim().isNotEmpty;

  /// Whether an official Facebook URL has been confirmed.
  bool get hasConfirmedFacebook =>
      facebookUrl != null && facebookUrl!.trim().isNotEmpty;

  /// Builds a WhatsApp `wa.me` URI with an optional prefilled message.
  Uri buildWhatsappUri([String? message]) {
    final trimmed = message?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return Uri.https('wa.me', '/$whatsappDigits');
    }
    return Uri.https(
      'wa.me',
      '/$whatsappDigits',
      <String, String>{'text': trimmed},
    );
  }

  /// Builds a `tel:` URI for direct calling.
  Uri get phoneUri => Uri(scheme: 'tel', path: '+$whatsappDigits');

  /// Builds a `mailto:` URI with optional subject and body.
  Uri buildEmailUri({String? subject, String? body}) {
    final queryParameters = <String, String>{};
    if (subject != null && subject.trim().isNotEmpty) {
      queryParameters['subject'] = subject.trim();
    }
    if (body != null && body.trim().isNotEmpty) {
      queryParameters['body'] = body.trim();
    }
    return Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
  }
}

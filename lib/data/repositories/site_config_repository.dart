import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';

/// Repository loading brand contact details, founder story, and feature configuration.
class SiteConfigRepository {
  /// Creates a [SiteConfigRepository].
  SiteConfigRepository({
    required AssetJsonService jsonService,
    this.assetPath = 'assets/data/site_config.json',
  }) : _jsonService = jsonService;

  final AssetJsonService _jsonService;
  final String assetPath;

  SiteConfig? _cached;

  /// Fallback synchronous configuration matching confirmed brand facts.
  static const SiteConfig defaults = SiteConfig(
    brandName: 'Paper Pen Publishing House',
    founder: 'Sayan Banik',
    founderRole: 'Software Engineer & Author',
    founderStory:
        'As a software engineer and published author, Sayan Banik co-founded Paper Pen Publishing House in 2022 alongside Rahul Kumar Routh to bridge the gap between readers and affordable books — combining engineering precision, author empathy, and community book fair energy across North Bengal.',
    founderInstagramUrl: 'https://www.instagram.com/sayanbanikauthor/',
    founderInstagramHandle: '@sayanbanikauthor',
    coFounder: 'Rahul Kumar Routh',
    establishedYear: 2022,
    phoneDisplay: '+91 8768412832',
    whatsappDigits: '918768412832',
    email: 'sayanbanikcob@gmail.com',
    operatingRegion: 'North Bengal, West Bengal, India',
    primaryFairs: ['Cooch Behar', 'Dinhata', 'Alipurduar'],
    hasPermanentPhysicalStore: false,
    onlineCheckoutEnabled: false,
    publishingStartingPriceInr: 499,
    instagramUrl: 'https://www.instagram.com/paper_pen_publishing_house/',
    instagramHandle: '@paper_pen_publishing_house',
  );

  /// Loads and caches the brand configuration from JSON.
  Future<SiteConfig> getConfig() async {
    if (_cached != null) return _cached!;
    final map = await _jsonService.loadJsonMap(assetPath);
    final social = map['socialLinks'] as Map<String, dynamic>? ?? const {};

    _cached = SiteConfig(
      brandName: (map['brandName'] as String?)?.trim() ?? defaults.brandName,
      founder: (map['founder'] as String?)?.trim() ?? defaults.founder,
      founderRole:
          (map['founderRole'] as String?)?.trim() ?? defaults.founderRole,
      founderStory:
          (map['founderStory'] as String?)?.trim() ?? defaults.founderStory,
      founderInstagramUrl:
          (map['founderInstagramUrl'] as String?)?.trim() ??
          defaults.founderInstagramUrl,
      founderInstagramHandle:
          (map['founderInstagramHandle'] as String?)?.trim() ??
          defaults.founderInstagramHandle,
      coFounder: (map['coFounder'] as String?)?.trim() ?? defaults.coFounder,
      establishedYear:
          (map['establishedYear'] as int?) ?? defaults.establishedYear,
      phoneDisplay:
          (map['phoneDisplay'] as String?)?.trim() ?? defaults.phoneDisplay,
      whatsappDigits:
          (map['whatsappDigits'] as String?)?.trim() ?? defaults.whatsappDigits,
      email: (map['email'] as String?)?.trim() ?? defaults.email,
      operatingRegion:
          (map['operatingRegion'] as String?)?.trim() ??
          defaults.operatingRegion,
      primaryFairs:
          (map['primaryFairs'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .toList(growable: false),
      hasPermanentPhysicalStore:
          (map['hasPermanentPhysicalStore'] as bool?) ?? false,
      onlineCheckoutEnabled: (map['onlineCheckoutEnabled'] as bool?) ?? false,
      publishingStartingPriceInr:
          (map['publishingStartingPriceInr'] as int?) ?? 499,
      instagramUrl:
          (social['instagramUrl'] as String?)?.trim() ?? defaults.instagramUrl,
      instagramHandle:
          (social['instagramHandle'] as String?)?.trim() ??
          defaults.instagramHandle,
      facebookUrl: (social['facebookUrl'] as String?)?.trim(),
      facebookPageName: (social['facebookPageName'] as String?)?.trim(),
    );
    return _cached!;
  }
}

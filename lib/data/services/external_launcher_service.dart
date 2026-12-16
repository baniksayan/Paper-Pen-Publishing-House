import 'package:url_launcher/url_launcher.dart';

/// Launches external URLs (WhatsApp, phone, email, and social profiles).
class ExternalLauncherService {
  /// Creates an [ExternalLauncherService].
  const ExternalLauncherService();

  /// Opens [uri] in an external browser or native handler.
  Future<bool> openUri(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

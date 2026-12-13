/// Canonical URLs and contact details shared by every locale.
///
/// Both content assets declare the same `links` block; the data source rejects
/// mismatches and shares one instance with every content object.
library;

class SiteLinks {
  const SiteLinks({
    required this.siteUrl,
    required this.email,
    required this.youTubeUrl,
    required this.youTubeHandleUrl,
    required this.gitHubUrl,
    required this.mediumUrl,
    required this.whatsAppUrl,
    required this.discordUrl,
    required this.linkedInUrl,
  });

  final String siteUrl;
  final String email;
  final String youTubeUrl;
  final String youTubeHandleUrl;
  final String gitHubUrl;
  final String mediumUrl;
  final String whatsAppUrl;
  final String discordUrl;
  final String linkedInUrl;
}

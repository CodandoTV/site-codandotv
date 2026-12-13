/// Immutable content models rendered by the site.
///
/// These are plain data classes: the copy and URLs live in the JSON assets in
/// `assets/content/`, loaded by the data layer through
/// `domain/repository.dart`.
library;

import 'package:codando_tv_site/domain/models/site_links.dart';

/// Kind of media rendered by a library or initiative card.
enum MediaKind { image, video, spotify, youTube }

/// Visual treatment of an initiative action link.
enum ActionVariant { whatsapp, discord, medium, course }

/// Footer social icon rendered inline.
enum SocialIcon { youTube, whatsApp, linkedIn, medium, gitHub }

class NavItem {
  const NavItem({required this.id, required this.label});

  /// Anchor id of the section the item points at.
  final String id;
  final String label;
}

class HeroContent {
  const HeroContent({
    required this.badge,
    required this.description,
    required this.youTubeLabel,
    required this.youTubeSubtitle,
  });

  final String badge;
  final String description;
  final String youTubeLabel;
  final String youTubeSubtitle;
}

class ChannelContent {
  const ChannelContent({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.paragraphs,
    required this.videoSrc,
    required this.videoAlt,
  });

  final String label;
  final String headingLead;
  final String headingAccent;
  final List<String> paragraphs;
  final String videoSrc;
  final String videoAlt;
}

class Creator {
  const Creator({
    required this.name,
    required this.role,
    required this.image,
    required this.url,
    this.nickname,
  });

  final String name;
  final String? nickname;
  final String role;
  final String image;
  final String url;
}

class CreatorsContent {
  const CreatorsContent({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.description,
    required this.featured,
    required this.members,
  });

  final String label;
  final String headingLead;
  final String headingAccent;
  final String description;
  final Creator featured;
  final List<Creator> members;
}

class MentoringContent {
  const MentoringContent({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.description,
    required this.invite,
    required this.cta,
    required this.emailHint,
  });

  final String label;
  final String headingLead;
  final String headingAccent;
  final String description;
  final String invite;
  final String cta;
  final String emailHint;
}

class Stat {
  const Stat({required this.id, required this.value, required this.label});

  final String id;
  final String value;
  final String label;

  Stat withValue(String nextValue) => Stat(id: id, value: nextValue, label: label);
}

class Repo {
  const Repo({required this.name, required this.stars, required this.url});

  final String name;
  final int stars;
  final String url;

  Repo withStars(int nextStars) => Repo(name: name, stars: nextStars, url: url);
}

class LibraryMedia {
  const LibraryMedia({required this.type, required this.src, required this.alt});

  final MediaKind type;
  final String src;
  final String alt;
}

class Library {
  const Library({
    required this.id,
    required this.title,
    required this.support,
    required this.description,
    required this.media,
    required this.repos,
  });

  final String id;
  final String title;
  final List<String> support;
  final String description;
  final LibraryMedia media;
  final List<Repo> repos;

  Library withStars(Map<String, int> stars) {
    if (stars.isEmpty) {
      return this;
    }

    return Library(
      id: id,
      title: title,
      support: support,
      description: description,
      media: media,
      repos: [
        for (final repo in repos)
          if (stars[repo.name] case final nextStars?) repo.withStars(nextStars) else repo,
      ],
    );
  }
}

class Video {
  const Video({
    required this.title,
    required this.description,
    required this.embedUrl,
    required this.categories,
  });

  final String title;
  final String description;
  final String embedUrl;
  final List<String> categories;
}

class VideosSection {
  const VideosSection({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.items,
  });

  final String label;
  final String headingLead;
  final String headingAccent;
  final List<Video> items;
}

class CommunityContent {
  const CommunityContent({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.description,
    required this.seeOnGitHub,
    required this.librariesLabel,
    required this.stats,
    required this.libraries,
    required this.videos,
  });

  /// Id of the stat card the build updates with the GitHub star total.
  static const starsStatId = 'stars';

  final String label;
  final String headingLead;
  final String headingAccent;
  final String description;
  final String seeOnGitHub;
  final String librariesLabel;
  final List<Stat> stats;
  final List<Library> libraries;
  final VideosSection videos;

  /// Returns a copy with the GitHub star counts applied.
  ///
  /// Each repo is updated by name and the stars stat receives the sum of the
  /// whole organization, matching the previous client-side behaviour. An empty
  /// map keeps the values baked into the content assets.
  CommunityContent withGitHubStars(Map<String, int> stars) {
    if (stars.isEmpty) {
      return this;
    }

    final total = stars.values.fold(0, (sum, value) => sum + value);
    return CommunityContent(
      label: label,
      headingLead: headingLead,
      headingAccent: headingAccent,
      description: description,
      seeOnGitHub: seeOnGitHub,
      librariesLabel: librariesLabel,
      stats: [
        for (final stat in stats)
          if (stat.id == starsStatId) stat.withValue('⭐ $total+') else stat,
      ],
      libraries: [for (final library in libraries) library.withStars(stars)],
      videos: videos,
    );
  }
}

class InitiativeMedia {
  const InitiativeMedia({required this.type, required this.src, required this.alt});

  final MediaKind type;
  final String src;
  final String alt;
}

class InitiativeAction {
  const InitiativeAction({required this.label, required this.url, required this.variant});

  final String label;
  final String url;
  final ActionVariant variant;
}

class Initiative {
  const Initiative({
    required this.id,
    required this.tag,
    required this.name,
    required this.description,
    required this.media,
    required this.actions,
    this.quote,
  });

  final String id;
  final String tag;
  final String name;
  final String description;
  final String? quote;
  final InitiativeMedia media;
  final List<InitiativeAction> actions;
}

class InitiativesContent {
  const InitiativesContent({
    required this.label,
    required this.headingLead,
    required this.headingAccent,
    required this.description,
    required this.items,
  });

  final String label;
  final String headingLead;
  final String headingAccent;
  final String description;
  final List<Initiative> items;
}

class FooterLink {
  const FooterLink({required this.label, required this.url, required this.icon});

  final String label;
  final String url;
  final SocialIcon icon;
}

class FooterContent {
  const FooterContent({
    required this.cta,
    required this.copyright,
    required this.links,
  });

  final String cta;
  final String copyright;
  final List<FooterLink> links;
}

class SiteContent {
  const SiteContent({
    required this.isDefault,
    required this.lang,
    required this.title,
    required this.description,
    required this.ogLocale,
    required this.siteTitle,
    required this.brandLead,
    required this.brandAccent,
    required this.skipLink,
    required this.navAriaLabel,
    required this.socialAriaLabel,
    required this.homeLabel,
    required this.links,
    required this.nav,
    required this.hero,
    required this.channel,
    required this.creators,
    required this.mentoring,
    required this.community,
    required this.initiatives,
    required this.footer,
  });

  final bool isDefault;
  final String lang;
  final String title;
  final String description;
  final String ogLocale;
  final String siteTitle;
  final String brandLead;
  final String brandAccent;
  final String skipLink;
  final String navAriaLabel;
  final String socialAriaLabel;
  final String homeLabel;
  final SiteLinks links;
  final List<NavItem> nav;
  final HeroContent hero;
  final ChannelContent channel;
  final CreatorsContent creators;
  final MentoringContent mentoring;
  final CommunityContent community;
  final InitiativesContent initiatives;
  final FooterContent footer;

  SiteContent withCommunity(CommunityContent community) => SiteContent(
    isDefault: isDefault,
    lang: lang,
    title: title,
    description: description,
    ogLocale: ogLocale,
    siteTitle: siteTitle,
    brandLead: brandLead,
    brandAccent: brandAccent,
    skipLink: skipLink,
    navAriaLabel: navAriaLabel,
    socialAriaLabel: socialAriaLabel,
    homeLabel: homeLabel,
    links: links,
    nav: nav,
    hero: hero,
    channel: channel,
    creators: creators,
    mentoring: mentoring,
    community: community,
    initiatives: initiatives,
    footer: footer,
  );
}

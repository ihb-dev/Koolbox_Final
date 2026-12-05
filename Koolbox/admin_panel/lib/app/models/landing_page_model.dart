// Landing page content model.
//
// Stored at Firestore: `settings/landing_page` (single document).
//
// The public landing page (static HTML+CSS at `Koolbox/landing_page/`) reads
// this doc directly via the Firebase Web SDK, so any changes made from the
// admin panel reflect on the marketing site without a redeploy.

class LandingPageModel {
  // ---- Brand / header ----
  String? brandName;
  String? tagline;
  String? logoUrl;
  // Browser-tab favicon. Usually a square version of the logo.
  String? faviconUrl;

  // ---- Hero section ----
  String? heroTitle;
  String? heroSubtitle;
  String? heroImageUrl;
  String? heroPrimaryCtaText;
  String? heroPrimaryCtaLink;
  String? heroSecondaryCtaText;
  String? heroSecondaryCtaLink;

  // ---- About section ----
  String? aboutTitle;
  String? aboutText;
  String? aboutImageUrl;

  // ---- Feature cards ----
  List<LandingFeatureItem>? features;

  // ---- How-it-works steps ----
  List<LandingStepItem>? howItWorks;

  // ---- Testimonials ----
  List<LandingTestimonialItem>? testimonials;

  // ---- App download section ----
  String? appDownloadTitle;
  String? appDownloadText;
  String? playStoreUrl;
  String? appStoreUrl;
  String? appMockupImageUrl;

  // ---- Contact / footer ----
  String? contactEmail;
  String? contactPhone;
  String? contactAddress;
  String? facebookUrl;
  String? instagramUrl;
  String? twitterUrl;
  String? linkedinUrl;
  String? youtubeUrl;
  String? footerText;

  // ---- Visibility ----
  bool? isPublished;

  LandingPageModel({
    this.brandName,
    this.tagline,
    this.logoUrl,
    this.faviconUrl,
    this.heroTitle,
    this.heroSubtitle,
    this.heroImageUrl,
    this.heroPrimaryCtaText,
    this.heroPrimaryCtaLink,
    this.heroSecondaryCtaText,
    this.heroSecondaryCtaLink,
    this.aboutTitle,
    this.aboutText,
    this.aboutImageUrl,
    this.features,
    this.howItWorks,
    this.testimonials,
    this.appDownloadTitle,
    this.appDownloadText,
    this.playStoreUrl,
    this.appStoreUrl,
    this.appMockupImageUrl,
    this.contactEmail,
    this.contactPhone,
    this.contactAddress,
    this.facebookUrl,
    this.instagramUrl,
    this.twitterUrl,
    this.linkedinUrl,
    this.youtubeUrl,
    this.footerText,
    this.isPublished,
  });

  LandingPageModel.fromJson(Map<String, dynamic> json) {
    brandName = json['brandName'];
    tagline = json['tagline'];
    logoUrl = json['logoUrl'];
    faviconUrl = json['faviconUrl'];

    heroTitle = json['heroTitle'];
    heroSubtitle = json['heroSubtitle'];
    heroImageUrl = json['heroImageUrl'];
    heroPrimaryCtaText = json['heroPrimaryCtaText'];
    heroPrimaryCtaLink = json['heroPrimaryCtaLink'];
    heroSecondaryCtaText = json['heroSecondaryCtaText'];
    heroSecondaryCtaLink = json['heroSecondaryCtaLink'];

    aboutTitle = json['aboutTitle'];
    aboutText = json['aboutText'];
    aboutImageUrl = json['aboutImageUrl'];

    if (json['features'] is List) {
      features = (json['features'] as List)
          .whereType<Map>()
          .map((e) => LandingFeatureItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (json['howItWorks'] is List) {
      howItWorks = (json['howItWorks'] as List)
          .whereType<Map>()
          .map((e) => LandingStepItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (json['testimonials'] is List) {
      testimonials = (json['testimonials'] as List)
          .whereType<Map>()
          .map((e) => LandingTestimonialItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    appDownloadTitle = json['appDownloadTitle'];
    appDownloadText = json['appDownloadText'];
    playStoreUrl = json['playStoreUrl'];
    appStoreUrl = json['appStoreUrl'];
    appMockupImageUrl = json['appMockupImageUrl'];

    contactEmail = json['contactEmail'];
    contactPhone = json['contactPhone'];
    contactAddress = json['contactAddress'];
    facebookUrl = json['facebookUrl'];
    instagramUrl = json['instagramUrl'];
    twitterUrl = json['twitterUrl'];
    linkedinUrl = json['linkedinUrl'];
    youtubeUrl = json['youtubeUrl'];
    footerText = json['footerText'];

    isPublished = json['isPublished'] as bool?;
  }

  Map<String, dynamic> toJson() {
    return {
      'brandName': brandName,
      'tagline': tagline,
      'logoUrl': logoUrl,
      'faviconUrl': faviconUrl,
      'heroTitle': heroTitle,
      'heroSubtitle': heroSubtitle,
      'heroImageUrl': heroImageUrl,
      'heroPrimaryCtaText': heroPrimaryCtaText,
      'heroPrimaryCtaLink': heroPrimaryCtaLink,
      'heroSecondaryCtaText': heroSecondaryCtaText,
      'heroSecondaryCtaLink': heroSecondaryCtaLink,
      'aboutTitle': aboutTitle,
      'aboutText': aboutText,
      'aboutImageUrl': aboutImageUrl,
      'features': (features ?? []).map((e) => e.toJson()).toList(),
      'howItWorks': (howItWorks ?? []).map((e) => e.toJson()).toList(),
      'testimonials': (testimonials ?? []).map((e) => e.toJson()).toList(),
      'appDownloadTitle': appDownloadTitle,
      'appDownloadText': appDownloadText,
      'playStoreUrl': playStoreUrl,
      'appStoreUrl': appStoreUrl,
      'appMockupImageUrl': appMockupImageUrl,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'contactAddress': contactAddress,
      'facebookUrl': facebookUrl,
      'instagramUrl': instagramUrl,
      'twitterUrl': twitterUrl,
      'linkedinUrl': linkedinUrl,
      'youtubeUrl': youtubeUrl,
      'footerText': footerText,
      'isPublished': isPublished ?? false,
    };
  }
}

class LandingFeatureItem {
  String? icon; // emoji or short text (so static HTML doesn't need asset hosting)
  String? title;
  String? description;

  LandingFeatureItem({this.icon, this.title, this.description});

  LandingFeatureItem.fromJson(Map<String, dynamic> json) {
    icon = json['icon'];
    title = json['title'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() => {
        'icon': icon,
        'title': title,
        'description': description,
      };
}

class LandingStepItem {
  String? title;
  String? description;
  // Optional image URL for the step (hero card in the "How it works" flow).
  String? imageUrl;

  LandingStepItem({this.title, this.description, this.imageUrl});

  LandingStepItem.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    imageUrl = json['imageUrl'];
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
      };
}

class LandingTestimonialItem {
  String? name;
  String? role;            // e.g. "Foodie", "Customer"
  String? avatarInitials;  // 1-2 chars shown when no avatar image is provided
  String? avatarUrl;       // optional override
  int? rating;             // 1..5
  String? quote;

  LandingTestimonialItem({
    this.name,
    this.role,
    this.avatarInitials,
    this.avatarUrl,
    this.rating,
    this.quote,
  });

  LandingTestimonialItem.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    role = json['role'];
    avatarInitials = json['avatarInitials'];
    avatarUrl = json['avatarUrl'];
    rating = (json['rating'] is num) ? (json['rating'] as num).toInt() : null;
    quote = json['quote'];
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'avatarInitials': avatarInitials,
        'avatarUrl': avatarUrl,
        'rating': rating,
        'quote': quote,
      };
}

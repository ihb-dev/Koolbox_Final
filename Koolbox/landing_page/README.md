# Koolbox — Landing Page

Static HTML + CSS marketing site. All copy and imagery on this page is pulled
at runtime from the shared Koolbox Firestore database
(`settings/landing_page`), so admins edit content from the admin panel
(**Service Management → Landing Page**) and changes appear here on the next
page load — no redeploy required.

## Files

| File                | Purpose                                                                 |
| ------------------- | ----------------------------------------------------------------------- |
| `index.html`        | Markup + fallback copy (renders instantly on a slow network)            |
| `styles.css`        | Peach / orange theme, all-CSS no-framework                              |
| `app.js`            | Hydrates the page from Firestore using the Firebase Web SDK (ESM CDN)   |
| `assets/logo.svg`   | Built-in Go 4 Food mascot used when no `logoUrl` is configured          |
| `assets/hero-phone.svg` | Default hero/CTA phone mockup (override via `heroImageUrl`)         |
| `assets/illu-*.svg` | Feature-section illustrations (Best Deals, Folder, Language, etc.)      |
| `assets/step-*.svg` | Default "How it works" illustrations                                    |

## Editing content

Open the admin panel → **Service Management → Landing Page**. Every field on
that screen maps to a field on this page:

- **Brand** → header logo, brand name, tagline
- **Hero section** → big headline, subtitle, image, primary/secondary CTAs
- **About section** → "Why Koolbox" block
- **Feature cards** → the five circular "Why Choose" cards (repeatable). Icons can be any of the built-in keys (`price`, `variety`, `truck`, `support`, `secure`) or an emoji / character.
- **How it works** → three step cards with dashed-arrow flow (repeatable). Each step accepts an optional image URL.
- **Testimonials** → repeatable cards with avatar/initials, star rating, quote
- **App download** → Play Store / App Store links, mockup image
- **Contact & Footer** → email, phone, address, socials, copyright
- **Publish toggle** → when off, the page shows a "Coming soon" placeholder

## Running locally

The landing page uses the **Firebase compat SDK** loaded via plain `<script>`
tags, so you can open `index.html` in two ways:

1. **Double-click `index.html`** — browser opens via `file://`. Page will
   render the full design with its built-in fallback copy. In most modern
   browsers Firestore will also load your admin-edited content. If your
   browser blocks Firestore network calls under file://, the page still
   shows the design (just with the baked-in defaults).
2. **Via any static server** — best for development because it matches
   production behavior and avoids browser quirks. Example:
   ```
   cd D:/GitHub/Koolbox/landing_page
   python -m http.server 8000
   # or
   npx serve .
   ```
   Then open `http://localhost:8000/`.

## Deploying

Any static host works: Firebase Hosting, Netlify, GitHub Pages, S3 + CloudFront.
The only runtime dependency is the Firebase Web SDK, loaded from Google's CDN.

## Firestore document shape

Collection `settings`, document `landing_page`:

```json
{
  "brandName": "Koolbox",
  "tagline": "Good food, fast delivery.",
  "logoUrl": "https://...",
  "heroTitle": "...",
  "heroSubtitle": "...",
  "heroImageUrl": "...",
  "heroPrimaryCtaText": "Order now",
  "heroPrimaryCtaLink": "#download",
  "heroSecondaryCtaText": "Become a partner",
  "heroSecondaryCtaLink": "#contact",
  "aboutTitle": "...",
  "aboutText": "...",
  "aboutImageUrl": "...",
  "features": [
    { "icon": "🍔", "title": "...", "description": "..." }
  ],
  "howItWorks": [
    { "title": "...", "description": "..." }
  ],
  "appDownloadTitle": "...",
  "appDownloadText": "...",
  "playStoreUrl": "...",
  "appStoreUrl": "...",
  "appMockupImageUrl": "...",
  "contactEmail": "...",
  "contactPhone": "...",
  "contactAddress": "...",
  "facebookUrl": "...",
  "instagramUrl": "...",
  "twitterUrl": "...",
  "linkedinUrl": "...",
  "youtubeUrl": "...",
  "footerText": "...",
  "isPublished": true
}
```

## Security

This page only **reads** the `settings/landing_page` document. Make sure your
Firestore security rules allow anonymous reads for that doc (but not writes):

```
match /settings/landing_page {
  allow read: if true;
  allow write: if request.auth != null
               && request.auth.token.role == "admin";
}
```

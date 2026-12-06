# Koolbox landing page

This static marketing page hydrates from the root fields in Firestore document
`settings/landing_page`. The public page remains on a neutral “not published”
state until it can read that document from the server and confirm
`isPublished: true`. Missing configuration, a missing document, an unpublished
document, or a failed read never reveals demo copy or fabricated contact details.

The Firebase Web configuration in `app.js` matches the existing Customer web
app configuration. Firebase client configuration is public; Firestore rules,
not a hidden API key, control access. Do not put service-account credentials in
browser code.

## Files

| File | Purpose |
| --- | --- |
| `index.html` | Landing-page structure; editable content is hydrated at runtime. |
| `styles.css` | Responsive page styles and neutral loading state. |
| `app.js` | Server-only Firestore read, publication check, and safe content rendering. |
| `assets/` | Local Koolbox mark and illustration assets. |

## Editing content

Use **Admin Panel → Service Management → Landing Page**. Provide verified
company copy, real contact information, approved imagery, and authentic
testimonials before publishing. The page supports these Firestore fields:

- Brand: `brandName`, `tagline`, `logoUrl`, `faviconUrl`
- Hero: `heroTitle`, `heroSubtitle`, `heroImageUrl`, primary/secondary CTA text and links
- About/features: `aboutTitle`, `aboutText`, `features`
- Steps and testimonials: `howItWorks`, `testimonials`
- App download: `appDownloadTitle`, `appDownloadText`, store URLs, and mockup image
- Contact/footer: `contactEmail`, `contactPhone`, `contactAddress`, social URLs, `footerText`
- Publication: `isPublished` (must be the boolean `true` to render publicly)

The Admin editor starts from neutral empty values. If existing settings cannot
be read from the server, it blocks saving until the operator retries; it will
not overwrite an unreadable document with defaults.

## Running locally

Serve the directory over HTTP so the Firebase SDK can contact Firestore:

```sh
cd Koolbox/landing_page
python3 -m http.server 8000
```

Opening `index.html` through `file://` may be blocked by browser networking
policies. In that case the page intentionally remains unpublished.

## Security and deployment

The Firestore policy is maintained in `Koolbox/customer/firestore.rules`:
public reads of `settings/landing_page` require explicit publication, and only
the owner-provisioned Admin role can edit the document. Landing-page image
uploads are separately restricted in `Koolbox/customer/storage.rules` to that
role, validated image formats, and the configured size limit.

Privacy and terms pages call the read-only `getPublicLegalContent` Cloud
Function, which returns only the two legal-text fields. `legal.js` sanitizes
that rich text before rendering. The pages never read `settings/constant`
directly, and Firestore rules keep that document private. Do not broaden
Firestore rules to make public policy content work. Apply reviewed rules and
functions through the project's approved deployment process; repository
changes do not deploy them.

// ==========================================================================
// Koolbox — landing page hydration (Firebase compat, no ES modules)
// --------------------------------------------------------------------------
// This file runs fine when the page is opened via `http://` OR directly
// from disk via `file://` (no local server required).
//
// It intentionally avoids ES module imports — `<script type="module">` is
// blocked under file:// by every modern browser. Instead we rely on the
// Firebase "compat" SDK which exposes a global `firebase` object through
// plain `<script>` tags loaded before this file.
//
// Reads `settings/landing_page` from Firestore and fills in every
// admin-editable slot on index.html. Sections that use repeating items
// (why-choose cards, how-it-works steps, testimonials, socials) are rendered
// here, so the admin can add/remove entries without touching HTML.
//
// Degrades gracefully:
//  * If Firestore is unreachable or CORS-blocked (common under file://),
//    the fallback copy in index.html + built-in defaults below stay on
//    screen — the page never looks "broken".
//  * If the admin unpublishes → "Coming soon" placeholder instead.
// ==========================================================================

(function () {
  "use strict";

  // Mirror of customer_web/lib/firebase_options.dart
  var firebaseConfig = {
      apiKey: "YOUR_API_KEY",
      authDomain: "YOUR_AUTH_DOMAIN",
      projectId: "YOUR_PROJECT_ID",
      storageBucket: "YOUR_STORAGE_BUCKET",
      messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
      appId: "YOUR_APP_ID",
      measurementId: "YOUR_MEASUREMENT_ID"
  };

  // If the compat scripts failed to load (e.g. offline, CSP, file:// + no net)
  // we skip Firestore entirely and let the fallback HTML stand.
  var firestoreReady = false;
  var db = null;
  try {
    if (window.firebase && firebase.initializeApp) {
      if (!firebase.apps.length) firebase.initializeApp(firebaseConfig);
      db = firebase.firestore();
      firestoreReady = true;
    }
  } catch (e) {
    console.warn("[Koolbox] Firebase SDK failed to initialize:", e);
  }

  // ------------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------------

  function setText(key, value) {
    if (value === undefined || value === null || value === "") return;
    document.querySelectorAll('[data-field="' + key + '"]').forEach(function (el) {
      el.textContent = value;
    });
  }

  /**
   * Universal sweep — every element with `data-field="X"` gets its
   * textContent replaced with `data.X` when that value is non-empty.
   * Elements that also declare `data-link-field="Y"` get `href` set from
   * `data.Y`. Elements that are initially [hidden] are revealed when their
   * data is present. This ensures new admin fields render automatically
   * without needing a matching setText() call.
   */
  function applyDataFields(data) {
    document.querySelectorAll("[data-field]").forEach(function (el) {
      var key = el.dataset.field;
      var val = data[key];
      if (val !== undefined && val !== null && val !== "") {
        // Preserve non-text children for elements that build their own
        // innerHTML elsewhere (hero title, cta title, why title) — those
        // are rebuilt with brand-name auto-accent in dedicated renderers.
        if (
          !el.classList.contains("hero-title") &&
          !el.classList.contains("cta-title") &&
          !el.classList.contains("why-title")
        ) {
          el.textContent = val;
        }
        if (el.hasAttribute("hidden")) el.removeAttribute("hidden");
      }
    });
    document.querySelectorAll("[data-link-field]").forEach(function (el) {
      var key = el.dataset.linkField;
      var val = data[key];
      if (val && val.trim && val.trim() !== "") el.setAttribute("href", val);
    });
  }

  function setHref(id, href) {
    if (!href) return;
    var el = document.getElementById(id);
    if (el) el.setAttribute("href", href);
  }

  function toggleHiddenByHref(id, href) {
    var el = document.getElementById(id);
    if (!el) return;
    if (href && href.trim() !== "") {
      el.href = href;
      el.hidden = false;
    } else {
      el.hidden = true;
    }
  }

  function esc(s) {
    return String(s == null ? "" : s)
      .split("&").join("&amp;")
      .split("<").join("&lt;")
      .split(">").join("&gt;")
      .split('"').join("&quot;")
      .split("'").join("&#039;");
  }

  function bustUrl(u) {
    if (!u) return u;
    return u + (u.indexOf("?") > -1 ? "&" : "?") + "t=" + Date.now();
  }

  // ------------------------------------------------------------------------
  // Default content (shown before Firestore responds / on offline / empty doc)
  // ------------------------------------------------------------------------

  var DEFAULT_WHY = [
    { icon: "price",   title: "Best Prices",       description: "Customize your meal your way — extra cheese, more spice & more!" },
    { icon: "variety", title: "Huge Food Variety", description: "Customize your meal your way — extra cheese, more spice & more!" },
    { icon: "truck",   title: "Fast Delivery",     description: "Our delivery partners bring your order quickly and safely." },
    { icon: "support", title: "24/7 Support",      description: "Always here to help whenever you need." },
    { icon: "secure",  title: "Secure Payments",   description: "Always here to help whenever you need." }
  ];

  var DEFAULT_STEPS = [
    { title: "Choose Food",  description: "Choose from the best eateries in your city.",           imageUrl: "assets/step-choose.svg" },
    { title: "Prepare Food", description: "Delivering deliciousness with speed, safety and care.", imageUrl: "assets/step-prepare.svg" },
    { title: "Delivered",    description: "Get your food hot & fresh in minutes.",                 imageUrl: "assets/step-deliver.svg" }
  ];

  var DEFAULT_TESTIMONIALS = [
    {
      name: "Floyd Miles",
      role: "Foodie",
      avatarInitials: "FM",
      rating: 4,
      quote:
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris."
    }
  ];

  // Inline SVGs for the "why choose" circular icons. Admin picks one by
  // name via the `icon` field (`price`, `variety`, `truck`, `support`,
  // `secure`) or any emoji/character which we fall back to.
  var WHY_ICONS = {
    price:   '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 7h14l4 5-8 9-10-10V7z"/><circle cx="8" cy="11" r="1.5" fill="currentColor" stroke="none"/><path d="M10 14l5-5"/></svg>',
    variety: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 10h16a8 8 0 0 1-16 0z" fill="currentColor" fill-opacity=".15"/><path d="M4 10h16"/><path d="M8 6c0-1 .5-2 2-2 .8 0 1 .6 2 .6 1.5 0 2-.6 2-1.1"/><path d="M3 20h18"/></svg>',
    truck:   '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="1" y="6" width="13" height="11" rx="2"/><path d="M14 9h4l3 4v4h-7"/><circle cx="6" cy="19" r="2"/><circle cx="17" cy="19" r="2"/></svg>',
    support: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 13a8 8 0 0 1 16 0v3a2 2 0 0 1-2 2h-1v-5h3"/><path d="M4 13v3a2 2 0 0 0 2 2h1v-5H4"/></svg>',
    secure:  '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2l8 4v6c0 5-3.5 9-8 10-4.5-1-8-5-8-10V6l8-4z"/><path d="M9 12l2 2 4-4"/></svg>'
  };

  // ------------------------------------------------------------------------
  // Renderers
  // ------------------------------------------------------------------------

  function renderBrand(data) {
    setText("brandName", data.brandName);
    if (data.brandName) {
      document.title =
        data.brandName + " — " + (data.tagline || "Fresh food, fast delivery.");
    }

    // Logo — swap header + footer logos when the admin uploaded one.
    //
    // If the uploaded logo is a *wordmark* (icon + brand text baked into the
    // image, like a typical company logo), showing the separate `.brand-text`
    // span next to it would duplicate the brand name. So: whenever a custom
    // logo is present we hide the brand-text span and let the image speak
    // for itself. The image gets extra horizontal room in that case.
    //
    // With no custom logo (fallback SVG mascot which is icon-only), we keep
    // the brand-text visible as before.
    var logoUrl = (data.logoUrl || "").trim();
    var hasCustomLogo = logoUrl !== "";

    if (hasCustomLogo) {
      var src = bustUrl(logoUrl);
      ["brand-logo", "footer-logo"].forEach(function (id) {
        var el = document.getElementById(id);
        if (el) {
          el.src = src;
          // Allow the logo to use its natural wide aspect ratio for wordmark
          // logos; a fixed square box would crop them.
          el.classList.add("brand-logo--custom");
        }
      });
    }

    // Toggle brand-name text visibility based on whether a custom logo
    // (likely a wordmark) was uploaded. Applies to header, footer, and
    // anywhere else the brand name appears next to a logo.
    document.querySelectorAll(".brand .brand-text").forEach(function (el) {
      el.style.display = hasCustomLogo ? "none" : "";
    });

    // Favicon — independent from logo, with logoUrl as a fallback.
    var faviconUrl = (data.faviconUrl || "").trim();
    var favicon = document.querySelector('link[rel="icon"]');
    if (favicon) {
      if (faviconUrl !== "") {
        favicon.href = bustUrl(faviconUrl);
        var ext = faviconUrl.split(".").pop().toLowerCase().split(/[?#]/)[0];
        if (ext === "png") favicon.type = "image/png";
        else if (ext === "svg") favicon.type = "image/svg+xml";
        else if (ext === "ico") favicon.type = "image/x-icon";
        else if (ext === "jpg" || ext === "jpeg") favicon.type = "image/jpeg";
      } else if (logoUrl !== "") {
        favicon.href = bustUrl(logoUrl);
      }
    }
  }

  function renderHero(data) {
    setHref("nav-cta", data.heroPrimaryCtaLink);

    var heroImg = document.getElementById("hero-image");
    if (heroImg && data.heroImageUrl && data.heroImageUrl.trim() !== "") {
      heroImg.src = data.heroImageUrl;
    }

    toggleHiddenByHref("hero-play-store", data.playStoreUrl);
    toggleHiddenByHref("hero-app-store", data.appStoreUrl);

    // Secondary CTA — only visible when both text and link are provided.
    var secondaryWrap = document.querySelector(".hero-secondary");
    var secText = (data.heroSecondaryCtaText || "").trim();
    var secLink = (data.heroSecondaryCtaLink || "").trim();
    if (secondaryWrap) {
      if (secText !== "") {
        secondaryWrap.hidden = false;
        var a = document.getElementById("hero-secondary-cta");
        if (a) {
          a.textContent = secText;
          if (secLink) a.href = secLink;
        }
      } else {
        secondaryWrap.hidden = true;
      }
    }

    applyBrandAccentTitle(
      ".hero-copy h1.hero-title",
      data.heroTitle,
      data.brandName
    );
  }

  function renderWhyHeading(data) {
    // The Why Choose heading is driven by the admin's "About Title" field.
    // This replaces the separate About section and keeps the page layout
    // clean: one headline for this section, no duplication with the old
    // standalone About block.
    applyBrandAccentTitle(
      ".why-title",
      data.aboutTitle,
      data.brandName
    );
  }

  // Shared helper for hero + CTA titles — auto-wraps the brand name in orange.
  function applyBrandAccentTitle(selector, title, brand) {
    title = (title || "").trim();
    brand = (brand || "").trim();
    if (title === "") return;
    var el = document.querySelector(selector);
    if (!el) return;
    if (brand && title.toLowerCase().indexOf(brand.toLowerCase()) > -1) {
      var idx = title.toLowerCase().indexOf(brand.toLowerCase());
      var before = title.slice(0, idx);
      var hit = title.slice(idx, idx + brand.length);
      var after = title.slice(idx + brand.length);
      el.innerHTML =
        esc(before) +
        '<span class="text-brand">' + esc(hit) + "</span>" +
        esc(after);
    } else {
      el.textContent = title;
    }
  }

  function renderWhy(features) {
    var grid = document.getElementById("why-grid");
    if (!grid) return;
    var items =
      Array.isArray(features) && features.length > 0 ? features : DEFAULT_WHY;

    var top = items.slice(0, 3);
    var rest = items.slice(3);

    function cardHtml(it) {
      var iconKey = (it.icon || "").toLowerCase();
      var inline = WHY_ICONS[iconKey];
      var iconMarkup = inline
        ? inline
        : '<span style="font-size:24px;">' + esc(it.icon || "★") + "</span>";
      return (
        '<div class="why-card">' +
        '<div class="why-icon">' + iconMarkup + "</div>" +
        "<h3>" + esc(it.title || "") + "</h3>" +
        "<p>" + esc(it.description || "") + "</p>" +
        "</div>"
      );
    }

    grid.innerHTML = top.map(cardHtml).join("");
    var existingRow2 = document.getElementById("why-grid-row2");
    if (existingRow2) existingRow2.remove();
    if (rest.length > 0) {
      var row2 = document.createElement("div");
      row2.id = "why-grid-row2";
      row2.className = "why-row2";
      row2.innerHTML = rest.map(cardHtml).join("");
      grid.after(row2);
    }
  }

  function renderSteps(steps) {
    var container = document.getElementById("steps-flow");
    if (!container) return;
    var items =
      Array.isArray(steps) && steps.length > 0 ? steps : DEFAULT_STEPS;

    container.innerHTML = items
      .map(function (s, i) {
        var fallback = DEFAULT_STEPS[i] && DEFAULT_STEPS[i].imageUrl;
        var img =
          s.imageUrl && s.imageUrl.trim() !== "" ? s.imageUrl : fallback || "";
        return (
          '<div class="step">' +
          '<div class="step-art">' +
          (img ? '<img src="' + esc(img) + '" alt="" loading="lazy"/>' : "") +
          "</div>" +
          "<h3>" + esc(s.title || "") + "</h3>" +
          "<p>" + esc(s.description || "") + "</p>" +
          "</div>"
        );
      })
      .join("");
  }

  function renderTestimonials(testimonials) {
    var grid = document.getElementById("testimonials-grid");
    if (!grid) return;
    var items =
      Array.isArray(testimonials) && testimonials.length > 0
        ? testimonials
        : DEFAULT_TESTIMONIALS;

    grid.innerHTML = items
      .map(function (t) {
        var stars = Math.max(0, Math.min(5, Number(t.rating) || 0));
        var starHtml = "";
        for (var i = 0; i < 5; i++) {
          starHtml +=
            '<svg viewBox="0 0 24 24" class="' +
            (i < stars ? "" : "star-off") +
            '"><path d="M12 2l3.1 6.5 7.1 1-5.1 5 1.2 7-6.3-3.4L5.7 21.5l1.2-7-5.1-5 7.1-1L12 2z"/></svg>';
        }
        var avatar = t.avatarUrl
          ? '<div class="avatar"><img src="' +
            esc(t.avatarUrl) +
            '" alt="' +
            esc(t.name || "") +
            '"/></div>'
          : '<div class="avatar">' +
            esc((t.avatarInitials || t.name || "?").substring(0, 2).toUpperCase()) +
            "</div>";
        return (
          '<article class="testimonial">' +
          '<header class="testimonial-head">' +
          avatar +
          "<div>" +
          '<div class="testimonial-name">' + esc(t.name || "") + "</div>" +
          (t.role ? '<div class="testimonial-role">' + esc(t.role) + "</div>" : "") +
          '<div class="stars" aria-label="' + stars + ' out of 5 stars">' + starHtml + "</div>" +
          "</div>" +
          "</header>" +
          '<p class="testimonial-quote">' + esc(t.quote || "") + "</p>" +
          "</article>"
        );
      })
      .join("");
  }

  function renderCta(data) {
    applyBrandAccentTitle(
      ".cta-copy h2.cta-title",
      data.appDownloadTitle,
      data.brandName
    );

    var mockup = document.getElementById("cta-image");
    if (mockup && (data.appMockupImageUrl || data.heroImageUrl)) {
      mockup.src = data.appMockupImageUrl || data.heroImageUrl;
    }

    toggleHiddenByHref("cta-play-store", data.playStoreUrl);
    toggleHiddenByHref("cta-app-store", data.appStoreUrl);
  }

  function renderFooter(data) {
    setText("footerAbout", data.footerAbout || data.aboutText);
    setText("contactEmail", data.contactEmail);
    setText("contactPhone", data.contactPhone);
    setText("contactAddress", data.contactAddress);
    setText("footerText", data.footerText);

    if (data.contactEmail) {
      var a = document.getElementById("contact-email");
      if (a) a.href = "mailto:" + data.contactEmail;
    }
    if (data.contactPhone) {
      var b = document.getElementById("contact-phone");
      if (b) b.href = "tel:" + String(data.contactPhone).replace(/\s+/g, "");
    }
    renderSocials(data);
  }

  function renderSocials(data) {
    var list = document.getElementById("social-list");
    if (!list) return;

    var entries = [
      { title: "Facebook",  url: data.facebookUrl,  svg: "M13 22v-8h3l1-4h-4V7.5c0-1 .3-1.5 1.6-1.5H17V2.1c-.3 0-1.4-.1-2.6-.1C11.8 2 10 3.7 10 6.9V10H7v4h3v8h3z" },
      { title: "Twitter",   url: data.twitterUrl,   svg: "M17.5 3H20.5l-6.5 7.4L21.8 21h-6l-4.7-6.1L5.8 21H2.8l7-8L2.2 3h6.1l4.2 5.6L17.5 3zm-1 16.2h1.7L7.6 4.7H5.9l10.6 14.5z" },
      { title: "Instagram", url: data.instagramUrl, svg: "M12 2.2c3.2 0 3.6 0 4.8.1 1.2.1 1.8.3 2.2.4.6.2 1 .5 1.4.9.4.4.7.9.9 1.4.2.4.3 1 .4 2.2.1 1.2.1 1.6.1 4.8s0 3.6-.1 4.8c-.1 1.2-.3 1.8-.4 2.2-.2.6-.5 1-.9 1.4-.4.4-.9.7-1.4.9-.4.2-1 .3-2.2.4-1.2.1-1.6.1-4.8.1s-3.6 0-4.8-.1c-1.2-.1-1.8-.3-2.2-.4-.6-.2-1-.5-1.4-.9-.4-.4-.7-.9-.9-1.4-.2-.4-.3-1-.4-2.2C2.2 15.6 2.2 15.2 2.2 12s0-3.6.1-4.8c.1-1.2.3-1.8.4-2.2.2-.6.5-1 .9-1.4.4-.4.9-.7 1.4-.9.4-.2 1-.3 2.2-.4C8.4 2.2 8.8 2.2 12 2.2zm0 3.1a6.7 6.7 0 1 0 0 13.4 6.7 6.7 0 0 0 0-13.4zm0 2a4.7 4.7 0 1 1 0 9.4 4.7 4.7 0 0 1 0-9.4zm5.1-2.3a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3z" },
      { title: "LinkedIn",  url: data.linkedinUrl,  svg: "M4.98 3.5a2.5 2.5 0 1 1 0 5 2.5 2.5 0 0 1 0-5zM3 9.5h4V21H3V9.5zm7 0h3.8v1.6h.1c.5-.9 1.8-1.9 3.7-1.9 4 0 4.7 2.6 4.7 6V21h-4v-5.3c0-1.3 0-3-1.8-3s-2.1 1.4-2.1 2.9V21h-4V9.5z" },
      { title: "YouTube",   url: data.youtubeUrl,   svg: "M23 7.2c-.3-1-1-1.8-2-2.1C19 4.6 12 4.6 12 4.6s-7 0-9 .5c-1 .3-1.7 1.1-2 2.1-.5 2-.5 4.8-.5 4.8s0 2.8.5 4.8c.3 1 1 1.8 2 2.1 2 .5 9 .5 9 .5s7 0 9-.5c1-.3 1.7-1.1 2-2.1.5-2 .5-4.8.5-4.8s0-2.8-.5-4.8zM10 15.5v-7l6 3.5-6 3.5z" }
    ];

    var shown = entries.filter(function (e) { return e.url && e.url.trim() !== ""; });
    var toRender = shown.length > 0 ? shown : [entries[0], entries[2], entries[3]];

    list.innerHTML = toRender
      .map(function (e) {
        return (
          "<li>" +
          '<a href="' + esc(e.url || "#") + '" aria-label="' + esc(e.title) + '" target="_blank" rel="noopener">' +
          '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="' + e.svg + '"/></svg>' +
          "</a></li>"
        );
      })
      .join("");
  }

  // ------------------------------------------------------------------------
  // Boot
  // ------------------------------------------------------------------------

  // Paint fallback content first so the page is never blank on slow network
  // or when Firestore is unavailable (which can happen under file://).
  renderWhy(null);
  renderSteps(null);
  renderTestimonials(null);
  renderSocials({});

  console.log("%c[Koolbox] Landing page hydrate starting…", "color:#FF790F;font-weight:700;");

  if (window.location.protocol === "file:") {
    console.info(
      "%c[Koolbox] Page loaded via file://. Firestore may still work in most browsers, " +
      "but if it's blocked the static fallback copy will be shown instead.",
      "color:#b84a00;"
    );
  }

  if (!firestoreReady || !db) {
    console.warn(
      "%c[Koolbox] Firebase SDK not available — showing static fallback content.",
      "color:#b84a00;font-weight:700;"
    );
    return; // leave HTML fallbacks in place
  }

  db.collection("settings")
    .doc("landing_page")
    .get()
    .then(function (snap) {
      if (!snap.exists) {
        console.warn(
          "%c[Koolbox] settings/landing_page does NOT exist in Firestore. " +
          "Save the Landing Page form in the admin panel to create it.",
          "color:#b84a00;font-weight:700;"
        );
        return;
      }

      var data = snap.data();
      console.groupCollapsed("%c[Koolbox] Loaded document", "color:#FF790F;font-weight:700;");
      console.log("brandName    :", data.brandName);
      console.log("logoUrl      :", data.logoUrl);
      console.log("faviconUrl   :", data.faviconUrl);
      console.log("heroTitle    :", data.heroTitle);
      console.log("features     :", (data.features || []).length, "item(s)");
      console.log("howItWorks   :", (data.howItWorks || []).length, "item(s)");
      console.log("testimonials :", (data.testimonials || []).length, "item(s)");
      console.log("isPublished  :", data.isPublished);
      console.log("full object  :", data);
      console.groupEnd();

      if (data.isPublished === false) {
        document.body.innerHTML =
          '<main style="min-height:100vh;display:grid;place-items:center;' +
          "font-family:Plus Jakarta Sans,system-ui,sans-serif;color:#5a5a66;" +
          'padding:24px;text-align:center;">' +
          '<div><h1 style="margin:0 0 8px;color:#1b1b1f;">Coming soon</h1>' +
          "<p>We're getting things ready. Check back soon.</p></div></main>";
        return;
      }

      applyDataFields(data);
      renderBrand(data);
      renderHero(data);
      renderWhyHeading(data);
      renderWhy(data.features);
      renderSteps(data.howItWorks);
      renderTestimonials(data.testimonials);
      renderCta(data);
      renderFooter(data);

      console.log("%c[Koolbox] Hydration complete ✔", "color:#2ca344;font-weight:700;");
    })
    .catch(function (err) {
      console.error(
        "%c[Koolbox] Failed to read settings/landing_page from Firestore:",
        "color:#d93025;font-weight:700;",
        err
      );
      if (window.location.protocol === "file:") {
        console.warn(
          "This usually happens under file:// because browsers restrict " +
          "network requests from that origin. Either serve the folder over " +
          "HTTP (e.g. `python -m http.server`) or deploy to Firebase Hosting."
        );
      } else {
        console.warn(
          "If this is a permission-denied error, update your Firestore rules:\n" +
          "match /settings/landing_page { allow read: if true; allow write: if request.auth != null; }"
        );
      }
    });
})();

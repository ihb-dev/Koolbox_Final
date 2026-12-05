// ==========================================================================
// Koolbox — landing page hydration (Firebase compat, no ES modules)
// --------------------------------------------------------------------------
// This file can be opened via `http://` or `file://`; without a verified
// Firestore read it intentionally keeps the site unpublished.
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
// Fails closed:
//  * The document is not rendered until a server-configured Firebase project
//    returns a published landing-page document.
//  * Missing settings, read errors, or an unpublished document show a neutral
//    placeholder instead of static demo claims or fictional contact details.
// ==========================================================================

(function () {
  "use strict";

  // Match the public web options already configured for the Customer app.
  // Firebase client configuration is public; authorization remains enforced
  // by Firestore rules. Never place server credentials in this object.
  var firebaseConfig = {
    apiKey: "AIzaSyCsKFVvJbBIIxwWtgZw2Lr6CqGufhMUY2A",
    authDomain: "koolbox-ae390.firebaseapp.com",
    projectId: "koolbox-ae390",
    storageBucket: "koolbox-ae390.firebasestorage.app",
    messagingSenderId: "799528744697",
    appId: "1:799528744697:web:334291946705f316285428"
  };

  // If the compat scripts failed to load (e.g. offline, CSP, or no network),
  // the page stays unpublished rather than showing stale HTML copy.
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
    var text = value === undefined || value === null ? "" : String(value);
    document.querySelectorAll('[data-field="' + key + '"]').forEach(function (el) {
      el.textContent = text;
    });
  }

  function safePublicLink(value, allowAnchor) {
    if (typeof value !== "string") return "";
    var link = value.trim();
    if (link === "") return "";
    if (allowAnchor && /^#[A-Za-z0-9_-]+$/.test(link)) return link;
    try {
      var parsed = new URL(link, window.location.href);
      if (parsed.protocol === "https:" || parsed.protocol === "http:") {
        return parsed.href;
      }
    } catch (_) {}
    return "";
  }

  /**
   * Universal sweep — every `data-field` is populated from the published
   * document, and missing values clear static placeholder text. Links are
   * restricted to web URLs or same-page anchors; hidden fields stay hidden
   * unless the document provides a value.
   */
  function applyDataFields(data) {
    document.querySelectorAll("[data-field]").forEach(function (el) {
      var key = el.dataset.field;
      var val = data[key];
      var hasValue = val !== undefined && val !== null && val !== "";
      // Preserve non-text children for elements that build their own
      // markup (hero title, CTA title, Why title); dedicated renderers set
      // those fields and clear them when the published document omits them.
      if (
        !el.classList.contains("hero-title") &&
        !el.classList.contains("cta-title") &&
        !el.classList.contains("why-title")
      ) {
        el.textContent = hasValue ? String(val) : "";
      }
      if (el.hasAttribute("hidden")) el.hidden = !hasValue;
    });
    document.querySelectorAll("[data-link-field]").forEach(function (el) {
      var key = el.dataset.linkField;
      var safeLink = safePublicLink(data[key], true);
      if (safeLink) el.setAttribute("href", safeLink);
      else el.removeAttribute("href");
    });
  }

  function toggleHiddenByHref(id, href) {
    var el = document.getElementById(id);
    if (!el) return;
    var safeLink = safePublicLink(href, false);
    if (safeLink) {
      el.href = safeLink;
      el.hidden = false;
    } else {
      el.removeAttribute("href");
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

  function renderComingSoon() {
    document.title = "Koolbox";
    document.body.innerHTML =
      '<main style="min-height:100vh;display:grid;place-items:center;' +
      'font-family:system-ui,sans-serif;color:#5a5a66;padding:24px;text-align:center;">' +
      '<div><h1 style="margin:0 0 8px;color:#1b1b1f;">Koolbox</h1>' +
      '<p>This page is not published yet. Please check back soon.</p></div></main>';
    document.body.classList.remove("hydrating");
  }

  // ------------------------------------------------------------------------
  // No fictional/default marketing content is rendered. Optional data-driven
  // sections stay hidden unless the published document supplies entries.
  // ------------------------------------------------------------------------

  var DEFAULT_WHY = [];
  var DEFAULT_STEPS = [];
  var DEFAULT_TESTIMONIALS = [];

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
      document.title = data.tagline
        ? data.brandName + " — " + data.tagline
        : data.brandName;
    }

    // Logo — swap header + footer logos when the admin uploaded one.
    //
    // If the uploaded logo is a *wordmark* (icon + brand text baked into the
    // image, like a typical company logo), showing the separate `.brand-text`
    // span next to it would duplicate the brand name. So: whenever a custom
    // logo is present we hide the brand-text span and let the image speak
    // for itself. The image gets extra horizontal room in that case.
    //
    // With no custom logo (local Koolbox mark), keep the brand name visible.
    var logoUrl = safePublicLink(data.logoUrl, false);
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

    // Favicon — independent from the content logo, using that as a fallback.
    var faviconUrl = safePublicLink(data.faviconUrl, false);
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
    var heroTitle = String(data.heroTitle || "").trim();
    var heroSection = document.getElementById("home");
    if (heroSection) heroSection.hidden = heroTitle === "";
    applyBrandAccentTitle(".hero-copy h1.hero-title", heroTitle, data.brandName);

    var navCta = document.getElementById("nav-cta");
    var navText = String(data.heroPrimaryCtaText || "").trim();
    var navLink = safePublicLink(data.heroPrimaryCtaLink, true);
    if (navCta) {
      navCta.textContent = navText;
      navCta.hidden = navText === "" || navLink === "";
      if (navLink) navCta.href = navLink;
      else navCta.removeAttribute("href");
    }

    var heroImg = document.getElementById("hero-image");
    var heroImage = safePublicLink(data.heroImageUrl, false);
    var heroVisual = heroImg && heroImg.closest(".hero-visual");
    if (heroImg && heroVisual) {
      heroVisual.hidden = heroImage === "";
      if (heroImage) heroImg.src = heroImage;
    }

    toggleHiddenByHref("hero-play-store", data.playStoreUrl);
    toggleHiddenByHref("hero-app-store", data.appStoreUrl);

    // Secondary CTA — only visible when both text and link are provided.
    var secondaryWrap = document.querySelector(".hero-secondary");
    var secText = String(data.heroSecondaryCtaText || "").trim();
    var secLink = safePublicLink(data.heroSecondaryCtaLink, true);
    if (secondaryWrap) {
      secondaryWrap.hidden = secText === "" || secLink === "";
      var secondaryLink = document.getElementById("hero-secondary-cta");
      if (secondaryLink) {
        secondaryLink.textContent = secText;
        if (secLink) secondaryLink.href = secLink;
        else secondaryLink.removeAttribute("href");
      }
    }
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
    var el = document.querySelector(selector);
    if (!el) return;
    if (title === "") {
      el.textContent = "";
      return;
    }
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
    var items = Array.isArray(features) ? features : DEFAULT_WHY;
    var section = grid.closest("section");
    if (section) section.hidden = items.length === 0;
    if (items.length === 0) {
      grid.innerHTML = "";
      return;
    }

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
    var items = Array.isArray(steps) ? steps : DEFAULT_STEPS;
    var section = container.closest("section");
    if (section) section.hidden = items.length === 0;
    if (items.length === 0) {
      container.innerHTML = "";
      return;
    }

    container.innerHTML = items
      .map(function (s) {
        var img = safePublicLink(s.imageUrl, false);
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
    var items = Array.isArray(testimonials) ? testimonials : DEFAULT_TESTIMONIALS;
    var section = grid.closest("section");
    if (section) section.hidden = items.length === 0;
    if (items.length === 0) {
      grid.innerHTML = "";
      return;
    }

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
        var avatarUrl = safePublicLink(t.avatarUrl, false);
        var avatar = avatarUrl
          ? '<div class="avatar"><img src="' +
            esc(avatarUrl) +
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
    var title = String(data.appDownloadTitle || "").trim();
    var text = String(data.appDownloadText || "").trim();
    var playStore = safePublicLink(data.playStoreUrl, false);
    var appStore = safePublicLink(data.appStoreUrl, false);
    var section = document.getElementById("download");
    if (section) section.hidden = !(title || text || playStore || appStore);

    applyBrandAccentTitle(".cta-copy h2.cta-title", title, data.brandName);

    var mockup = document.getElementById("cta-image");
    var mockupVisual = mockup && mockup.closest(".cta-visual");
    var mockupUrl = safePublicLink(data.appMockupImageUrl || data.heroImageUrl, false);
    if (mockup && mockupVisual) {
      mockupVisual.hidden = mockupUrl === "";
      if (mockupUrl) mockup.src = mockupUrl;
    }

    toggleHiddenByHref("cta-play-store", playStore);
    toggleHiddenByHref("cta-app-store", appStore);
  }

  function renderFooter(data) {
    setText("footerAbout", data.footerAbout || data.aboutText);
    setText("footerText", data.footerText);

    ["contactEmail", "contactPhone", "contactAddress"].forEach(function (field) {
      var value = String(data[field] || "").trim();
      var text = document.querySelector('[data-field="' + field + '"]');
      var row = text && text.closest("li");
      if (row) row.hidden = value === "";
      if (text) text.textContent = value;
    });

    var email = String(data.contactEmail || "").trim();
    var phone = String(data.contactPhone || "").trim();
    var emailLink = document.getElementById("contact-email");
    var phoneLink = document.getElementById("contact-phone");
    if (emailLink && email !== "") emailLink.href = "mailto:" + email;
    if (phoneLink && phone !== "") phoneLink.href = "tel:" + phone.replace(/\s+/g, "");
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

    var shown = entries.map(function (entry) {
      return {title: entry.title, url: safePublicLink(entry.url, false), svg: entry.svg};
    }).filter(function (entry) { return entry.url !== ""; });
    list.hidden = shown.length === 0;
    if (shown.length === 0) {
      list.innerHTML = "";
      return;
    }

    list.innerHTML = shown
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

  // Remove all non-verified repeated content before the Firestore request.
  // The body remains in a neutral loading state until publication is confirmed.
  renderWhy(null);
  renderSteps(null);
  renderTestimonials(null);
  renderSocials({});

  console.log("%c[Koolbox] Landing page hydrate starting…", "color:#FF790F;font-weight:700;");

  if (window.location.protocol === "file:") {
    console.info(
      "%c[Koolbox] Page loaded via file://. Firestore may be unavailable; " +
      "the site will remain unpublished unless settings can be verified.",
      "color:#b84a00;"
    );
  }

  if (!firestoreReady || !db) {
    console.warn(
      "%c[Koolbox] Firebase settings unavailable — keeping the page unpublished.",
      "color:#b84a00;font-weight:700;"
    );
    renderComingSoon();
    return;
  }

  db.collection("settings")
    .doc("landing_page")
    .get({source: "server"})
    .then(function (snap) {
      if (!snap.exists) {
        console.warn(
          "%c[Koolbox] settings/landing_page does not exist; keeping the page unpublished.",
          "color:#b84a00;font-weight:700;"
        );
        renderComingSoon();
        return;
      }

      var data = snap.data();
      if (data.isPublished !== true) {
        renderComingSoon();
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
      document.body.classList.remove("hydrating");
      var robots = document.querySelector('meta[name="robots"]');
      if (robots) robots.setAttribute("content", "index,follow");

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
          "Landing page settings are not publicly readable. Do not broaden " +
          "Firestore rules without an approved access design."
        );
      }
      renderComingSoon();
    });
})();

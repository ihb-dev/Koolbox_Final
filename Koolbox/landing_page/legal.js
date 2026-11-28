// ==========================================================================
// Koolbox — legal page hydration (Firebase compat, no ES modules)
// --------------------------------------------------------------------------
// Shared script for privacy-policy.html and terms.html. Each page calls
// `window.hydrateLegal({ field, title })` once with the Firestore field it
// wants to render. Content lives at `settings/constant` (populated by the
// admin's "Policy Settings" module) — same text the mobile apps show, so
// there's one source of truth.
//
// Built to work under file:// (double-clicked HTML) as well as http://.
// Uses Firebase compat SDK — loaded via traditional <script> tags in the
// page — instead of ES modules, which browsers block on file:// origins.
// ==========================================================================

(function () {
  "use strict";

  // ─── Replace with YOUR Firebase Web project credentials ──────────────
  // Firebase Console → Project Settings → General → Your apps → Web app
  // → Firebase SDK snippet → "Config". The landing page reads Privacy
  // Policy / Terms text out of the same Firestore the admin panel writes.
  var firebaseConfig = {
    apiKey: "YOUR_FIREBASE_WEB_API_KEY",
    authDomain: "YOUR_PROJECT_ID.firebaseapp.com",
    projectId: "YOUR_PROJECT_ID",
    storageBucket: "YOUR_PROJECT_ID.appspot.com",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_FIREBASE_WEB_APP_ID",
    measurementId: "YOUR_MEASUREMENT_ID"
  };

  var firestoreReady = false;
  var db = null;
  try {
    if (window.firebase && firebase.initializeApp) {
      if (!firebase.apps.length) firebase.initializeApp(firebaseConfig);
      db = firebase.firestore();
      firestoreReady = true;
    }
  } catch (e) {
    console.warn("[legal] Firebase SDK failed to initialize:", e);
  }

  // ---- helpers (mirrors the ones in app.js, kept local) -----------------

  function setText(key, value) {
    if (value === undefined || value === null || value === "") return;
    document.querySelectorAll('[data-field="' + key + '"]').forEach(function (el) {
      el.textContent = value;
    });
  }

  function bustUrl(u) {
    if (!u) return u;
    return u + (u.indexOf("?") > -1 ? "&" : "?") + "t=" + Date.now();
  }

  // ---- brand + header + footer sync (shared with the main landing page) --

  function hydrateBrandAndFooter() {
    if (!firestoreReady) return Promise.resolve();
    return db
      .collection("settings")
      .doc("landing_page")
      .get()
      .then(function (snap) {
        if (!snap.exists) return;
        var data = snap.data();

        setText("brandName", data.brandName);
        setText("tagline", data.tagline);
        setText("contactAddress", data.contactAddress);
        setText("contactEmail", data.contactEmail);
        setText("contactPhone", data.contactPhone);
        setText("footerText", data.footerText);
        setText("footerAbout", data.footerAbout || data.aboutText);

        if (data.contactEmail) {
          var a = document.getElementById("contact-email");
          if (a) a.href = "mailto:" + data.contactEmail;
        }
        if (data.contactPhone) {
          var b = document.getElementById("contact-phone");
          if (b) b.href = "tel:" + String(data.contactPhone).replace(/\s+/g, "");
        }

        // Logo + brand-text handling — mirrors renderBrand() in app.js so the
        // header on the legal pages behaves the same way as the main page.
        //
        // Wordmark logos (icon + brand text baked into the image) would
        // duplicate the brand name if shown alongside the text span. So:
        // whenever a custom logo is uploaded we hide .brand-text and let
        // the image speak for itself. Fallback icon-only mark keeps the
        // text next to it.
        var logoUrl = (data.logoUrl || "").trim();
        var hasCustomLogo = logoUrl !== "";

        if (hasCustomLogo) {
          var src = bustUrl(logoUrl);
          ["brand-logo", "footer-logo"].forEach(function (id) {
            var el = document.getElementById(id);
            if (el) {
              el.src = src;
              el.classList.add("brand-logo--custom");
            }
          });
        }

        document.querySelectorAll(".brand .brand-text").forEach(function (el) {
          el.style.display = hasCustomLogo ? "none" : "";
        });

        var faviconUrl = (data.faviconUrl || "").trim();
        var favicon = document.querySelector('link[rel="icon"]');
        if (favicon) {
          if (faviconUrl) favicon.href = bustUrl(faviconUrl);
          else if (logoUrl) favicon.href = bustUrl(logoUrl);
        }

        if (data.brandName) {
          document.title =
            document.title.split("—")[0].trim() + " — " + data.brandName;
        }
      })
      .catch(function (e) {
        console.warn("[legal] could not load brand/footer:", e);
      });
  }

  // ---- article body from settings/constant -------------------------------

  function hydrateArticle(field, title) {
    var mount = document.getElementById("legal-article");
    if (!mount) return Promise.resolve();

    if (!firestoreReady) {
      mount.innerHTML = emptyState(title);
      return Promise.resolve();
    }

    return db
      .collection("settings")
      .doc("constant")
      .get()
      .then(function (snap) {
        if (!snap.exists) {
          mount.innerHTML = emptyState(title);
          return;
        }
        var data = snap.data();
        var html = (data[field] || "").trim();
        if (!html) {
          mount.innerHTML = emptyState(title);
          return;
        }
        // Admin-authored HTML from the rich-text editor in Policy Settings.
        // Trusted content (only the admin can write it) so we render as-is.
        mount.innerHTML = html;

        console.log(
          "%c[Koolbox] " + (title || field) + " rendered ✔ (" + html.length + " chars)",
          "color:#2ca344;font-weight:700;"
        );
      })
      .catch(function (err) {
        console.error(
          "%c[Koolbox] Failed to load " + field + " from settings/constant:",
          "color:#d93025;font-weight:700;",
          err
        );
        if (window.location.protocol === "file:") {
          console.warn(
            "file:// origin + browser CORS. Serve the folder over HTTP " +
            "(e.g. `python -m http.server`) to see live content."
          );
        } else {
          console.warn(
            "If permission-denied: match /settings/constant { allow read: if true; }"
          );
        }
        mount.innerHTML = errorState(title);
      });
  }

  function emptyState(title) {
    return (
      '<div class="legal-empty">' +
      "<h2>" + (title || "This page") + " is not available yet</h2>" +
      "<p>The content hasn't been published yet. Please check back soon.</p>" +
      "</div>"
    );
  }

  function errorState(title) {
    return (
      '<div class="legal-empty">' +
      "<h2>Couldn't load " + (title || "content") + "</h2>" +
      "<p>Please refresh the page or come back in a moment.</p>" +
      "</div>"
    );
  }

  // ---- public entry point ------------------------------------------------

  /**
   * Called from privacy-policy.html and terms.html.
   * Exposed on `window` so the inline bootstrap script can reach it
   * without ES-module imports.
   */
  window.hydrateLegal = function (opts) {
    var field = opts && opts.field;
    var title = opts && opts.title;
    console.log(
      "%c[Koolbox] Loading " + (title || field) + " from settings/constant." + field + "…",
      "color:#FF790F;font-weight:700;"
    );
    // Fire in parallel — they hit different documents.
    hydrateBrandAndFooter();
    hydrateArticle(field, title);
  };
})();

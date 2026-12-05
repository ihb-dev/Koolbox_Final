// ==========================================================================
// Koolbox — legal page hydration (Firebase compat, no ES modules)
// --------------------------------------------------------------------------
// Shared script for privacy-policy.html and terms.html. Each page calls
// `window.hydrateLegal({ field, title })` once with the public policy field
// it wants to render. The fields are returned by the narrow, read-only
// getPublicLegalContent callable; the page never reads settings/constant.
//
// Firebase compat SDKs are loaded via traditional <script> tags so this
// script needs no ES modules. A local HTTP server is recommended; Firebase
// may reject file:// origins.
// ==========================================================================

(function () {
  "use strict";

  // Match the public Customer web app options. These are client identifiers,
  // not secrets; backend access remains constrained by rules and callable APIs.
  var firebaseConfig = {
    apiKey: "AIzaSyCsKFVvJbBIIxwWtgZw2Lr6CqGufhMUY2A",
    authDomain: "koolbox-ae390.firebaseapp.com",
    projectId: "koolbox-ae390",
    storageBucket: "koolbox-ae390.firebasestorage.app",
    messagingSenderId: "799528744697",
    appId: "1:799528744697:web:334291946705f316285428"
  };

  var firebaseReady = false;
  var db = null;
  var functions = null;
  try {
    if (window.firebase && firebase.initializeApp) {
      if (!firebase.apps.length) firebase.initializeApp(firebaseConfig);
      db = firebase.firestore();
      functions = firebase.app().functions("us-central1");
      firebaseReady = true;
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

  function safeImageUrl(value) {
    if (typeof value !== "string" || !value.trim()) return "";
    try {
      var url = new URL(value.trim(), window.location.href);
      return url.protocol === "https:" ? url.href : "";
    } catch (_) {
      return "";
    }
  }

  function bustUrl(u) {
    if (!u) return u;
    return u + (u.indexOf("?") > -1 ? "&" : "?") + "t=" + Date.now();
  }

  // ---- brand + header + footer sync (shared with the main landing page) --

  function hydrateBrandAndFooter() {
    if (!firebaseReady || !db) return Promise.resolve();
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
        var logoUrl = safeImageUrl(data.logoUrl || "");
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

        var faviconUrl = safeImageUrl(data.faviconUrl || "");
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

  // ---- policy content from the public legal callable ----------------------

  var legalFields = {
    privacyPolicy: "Privacy Policy",
    termsAndConditions: "Terms & Conditions"
  };

  // Render only a small set of formatting elements. Policy content comes from
  // an admin rich-text field, so it must not be trusted as executable HTML.
  function sanitizePolicyHtml(html) {
    var parsed = new DOMParser().parseFromString(html, "text/html");
    var allowedTags = new Set([
      "A", "ABBR", "B", "BLOCKQUOTE", "BR", "CAPTION", "CODE", "DD",
      "DEL", "DIV", "DL", "DT", "EM", "H1", "H2", "H3", "H4", "H5",
      "H6", "HR", "I", "LI", "OL", "P", "PRE", "S", "SPAN", "STRONG",
      "SUB", "SUP", "TABLE", "TBODY", "TD", "TFOOT", "TH", "THEAD",
      "TR", "U", "UL"
    ]);
    var discardedTags = new Set([
      "SCRIPT", "STYLE", "IFRAME", "OBJECT", "EMBED", "SVG", "MATH",
      "FORM", "INPUT", "BUTTON", "TEXTAREA", "SELECT", "VIDEO", "AUDIO"
    ]);

    function copyNode(node) {
      if (node.nodeType === Node.TEXT_NODE) {
        return document.createTextNode(node.nodeValue || "");
      }
      if (node.nodeType !== Node.ELEMENT_NODE) return document.createDocumentFragment();

      var tag = node.tagName.toUpperCase();
      if (discardedTags.has(tag)) return document.createDocumentFragment();
      if (!allowedTags.has(tag)) {
        var unwrapped = document.createDocumentFragment();
        Array.from(node.childNodes).forEach(function (child) {
          unwrapped.appendChild(copyNode(child));
        });
        return unwrapped;
      }

      var safe = document.createElement(tag.toLowerCase());
      if (tag === "A") {
        var href = node.getAttribute("href");
        if (href) {
          try {
            var url = new URL(href, window.location.href);
            if (["http:", "https:", "mailto:", "tel:"].indexOf(url.protocol) !== -1) {
              safe.setAttribute("href", url.href);
              safe.setAttribute("rel", "noopener noreferrer");
            } else if (href.charAt(0) === "#") {
              safe.setAttribute("href", href);
            }
          } catch (_) {
            // Invalid links are kept as plain text.
          }
        }
      }
      Array.from(node.childNodes).forEach(function (child) {
        safe.appendChild(copyNode(child));
      });
      return safe;
    }

    var fragment = document.createDocumentFragment();
    Array.from(parsed.body.childNodes).forEach(function (child) {
      fragment.appendChild(copyNode(child));
    });
    return fragment;
  }

  function renderState(mount, heading, message) {
    var state = document.createElement("div");
    state.className = "legal-empty";
    var headingElement = document.createElement("h2");
    headingElement.textContent = heading;
    var messageElement = document.createElement("p");
    messageElement.textContent = message;
    state.appendChild(headingElement);
    state.appendChild(messageElement);
    mount.replaceChildren(state);
  }

  function hydrateArticle(field, title) {
    var mount = document.getElementById("legal-article");
    if (!mount) return Promise.resolve();
    if (!Object.prototype.hasOwnProperty.call(legalFields, field)) {
      renderState(mount, "This page is not available yet",
        "The requested policy is not available.");
      return Promise.resolve();
    }

    if (!firebaseReady || !functions) {
      renderState(mount, (title || "This page") + " is not available yet",
        "Please try again later.");
      return Promise.resolve();
    }

    return functions.httpsCallable("getPublicLegalContent")()
      .then(function (result) {
        var data = result && result.data ? result.data : {};
        var html = typeof data[field] === "string" ? data[field].trim() : "";
        if (!html) {
          renderState(mount, (title || "This page") + " is not available yet",
            "The content hasn't been published yet. Please check back soon.");
          return;
        }
        mount.replaceChildren(sanitizePolicyHtml(html));
      })
      .catch(function (err) {
        console.error("[legal] Failed to load public " + field + ".", err);
        renderState(mount, "Couldn't load " + (title || "content"),
          "Please refresh the page or come back in a moment.");
      });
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
    // The published brand document and the public legal callable are read in
    // parallel; neither grants direct public access to settings/constant.
    hydrateBrandAndFooter();
    hydrateArticle(field, title);
  };
})();

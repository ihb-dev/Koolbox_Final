/*!
 * Documenter 2.0
 * http://rxa.li/documenter
 *
 * Copyright 2011, Xaver Birsak
 * http://revaxarts.com
 */
$(document).ready(function() {
    var timeout,
        sections = [],
        sectionscount = 0,
        win = $(window),
        sidebar = $('#documenter_sidebar'),
        nav = $('#documenter_nav'),
        logo = $('#documenter_logo'),
        navanchors = nav.find('a'),
        timeoffset = 50,
        hash = location.hash || null,
        iDeviceNotOS4 = (navigator.userAgent.match(/iphone|ipod|ipad/i) && !navigator.userAgent.match(/OS 5/i)) || false,
        badIE = $('html').prop('class').match(/ie(6|7|8)/) || false;

    // Handle external links (open in new window)
    $('a[href^=http]').on('click', function() {
        window.open($(this).attr('href'));
        return false;
    });

    // Initialize sections array
    function updateSections() {
        sections = [];
        // Track top-level <section> elements AND any <h3 id="..."> heading
        // so sub-anchors that live inside a single <section> (e.g. the
        // Upgrade Guide's "GitHub Desktop" and "Manual Upgrade" headings)
        // also activate their sidebar links as the user scrolls.
        var sectionselector = nav.find('ol').length ? 'section, h4, h3[id]' : 'section, h3[id]';
        $(sectionselector).each(function(i, e) {
            var _this = $(this);
            if (!this.id) return;
            var p = {
                id: this.id,
                pos: _this.offset().top
            };
            sections.push(p);
        });
        // Sort by vertical position because h3[id] elements may appear
        // between sections and produce an out-of-order array otherwise.
        sections.sort(function(a, b) { return a.pos - b.pos; });
        sectionscount = sections.length;
    }

    // Handle smooth scrolling for non-IE browsers
    if (!badIE) {
        window.scrollTo(0, 0);
        $('a[href^=#]').on('click touchstart', function() {
            hash = $(this).attr('href');
            $.scrollTo.window().queue([]).stop();
            goTo(hash);
            return false;
        });

        // Go to hash on page load
        if (hash) {
            setTimeout(function() {
                goTo(hash);
            }, 500);
        }
    }

    // Update sections on load and resize
    win.on('load resize', function() {
        updateSections();
    });

    // Handle scroll event
    win.on('scroll', function() {
        clearTimeout(timeout);
        timeout = setTimeout(function() {
            // Update sections to account for dynamic content
            updateSections();
            var pos = window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop;

            // Handle iDeviceNotOS4
            if (iDeviceNotOS4) {
                sidebar.css({ height: document.height });
                logo.css({ 'margin-top': pos });
            }

            // Activate nav element at current position
            activateNav(pos);
        }, timeoffset);
    }).trigger('scroll');

    // Handle iDeviceNotOS4 click events
    if (iDeviceNotOS4) {
        nav.find('a').on('click', function() {
            setTimeout(function() {
                win.trigger('scroll');
            }, 500); // Match duration
        });
        window.scrollTo(0, 0);
    }

    // Scroll to section and update hash
    function goTo(hash, changehash = true) {
        win.off('hashchange');
        hash = hash.replace(/!\//, '');
        var target = $(hash);
        if (target.length) {
            win.stop().scrollTo(target, 500, {
                easing: 'swing',
                axis: 'y'
            });
            if (changehash) {
                var l = location;
                location.href = (l.protocol + '//' + l.host + l.pathname + '#' + hash.substr(1));
            }
        }
        win.on('hashchange', hashchange);
    }

    // Handle hash change
    function hashchange() {
        goTo(location.hash, false);
    }

    // Activate current nav element
    function activateNav(pos) {
        // Activation threshold = how many pixels below the viewport top
        // a section's top edge may sit and still be considered "current."
        // Must be >= the `scroll-margin-top` we apply to anchored
        // headings (currently 80px). Otherwise smooth-scrolling to a
        // sub-link like "Manual Upgrade" lands the heading 80px below
        // the top but the spy at threshold=50 still thinks the previous
        // section is active, leaving the wrong sidebar link highlighted.
        var offset = 110;
        win.off('hashchange');
        let currentSection = null;

        // Find the current section
        for (let i = 0; i < sectionscount; i++) {
            if (sections[i].pos <= pos + offset) {
                currentSection = sections[i];
            } else {
                break;
            }
        }

        if (currentSection) {
            navanchors.removeClass('current');
            var current = navanchors.filter(`[href="#${currentSection.id}"]`);
            if (current.length) {
                current.addClass('current');
                var parent = current.parent().parent();
                var next = current.next();
                var hasSub = next.is('ul');
                var isSub = !parent.is('#documenter_nav');

                nav.find('ol:visible').not(parent).slideUp('fast');
                if (isSub) {
                    parent.prev().addClass('current');
                    parent.stop().slideDown('fast');
                    // Keep the parent <li> in sync so the chevron caret
                    // reflects the open state — without this the group
                    // is visually open but the arrow still points right.
                    parent.parent('li').addClass('open');
                } else if (hasSub) {
                    next.stop().slideDown('fast');
                }
            }
        }
        win.on('hashchange', hashchange);
    }

    // ------------------------------------------------------------------
    // Collapsible sidebar groups
    // ------------------------------------------------------------------
    // Any <li> in the sidebar that owns a nested <ul> becomes a
    // collapsible group. The parent link gets a `.has-sub` class so we
    // can render a caret + style it, and the nested list is hidden until
    // the user clicks the parent (or a child below it is current).
    nav.find('li > ul').each(function() {
        var subList = $(this);
        var parentLi = subList.parent('li');
        var parentLink = parentLi.children('a').first();

        parentLink.addClass('has-sub');
        subList.addClass('sub-list');

        parentLink.on('click', function(e) {
            // Toggle open/closed. We DON'T preventDefault — letting the
            // anchor still jump to its section preserves the existing
            // smooth-scroll behaviour for users who do want to navigate
            // to the group landing section.
            parentLi.toggleClass('open');
            subList.stop(true, true).slideToggle(200);
        });
    });

    // Auto-open the group that contains the initially-active link so
    // the user lands inside a visible sub-list when deep-linking.
    nav.find('a.current').closest('li.sub-list, ul.sub-list').each(function() {
        $(this).show().closest('li').addClass('open');
    });

    // When a sub-list link becomes current via scroll-spy, expand its
    // parent group automatically.
    nav.on('click', 'ul.sub-list a', function() {
        $(this).closest('ul.sub-list').show().closest('li').addClass('open');
    });

    // Make code pretty
    window.prettyPrint && prettyPrint();

    // ------------------------------------------------------------------
    // Step screenshot lightbox
    // ------------------------------------------------------------------
    // Clicking any image inside a .step-image frame opens it full-screen
    // with a dim backdrop, scaled-to-fit image, caption, and a close
    // button. Closable via close button, backdrop click, or Escape key.
    var $lightbox = $('#step-lightbox');
    if ($lightbox.length) {
        var $lightboxImg = $lightbox.find('.step-lightbox-img');
        var $lightboxCaption = $lightbox.find('.step-lightbox-caption');

        function openLightbox(src, alt) {
            $lightboxImg.attr('src', src).attr('alt', alt || '');
            $lightboxCaption.text(alt || '');
            $lightbox.addClass('is-open').attr('aria-hidden', 'false');
            $('body').addClass('lightbox-open');
        }

        function closeLightbox() {
            $lightbox.removeClass('is-open').attr('aria-hidden', 'true');
            $('body').removeClass('lightbox-open');
            // Clear the src after the fade so closing fully releases the image
            setTimeout(function () { $lightboxImg.attr('src', ''); }, 200);
        }

        // Open on step image click
        $(document).on('click', '.step-image img', function () {
            openLightbox(this.src, this.alt);
        });

        // Close: backdrop click OR explicit close button
        $lightbox.on('click', function (e) {
            if (e.target === this || $(e.target).hasClass('step-lightbox-close')) {
                closeLightbox();
            }
        });

        // Close: Escape key
        $(document).on('keydown', function (e) {
            if (e.key === 'Escape' && $lightbox.hasClass('is-open')) {
                closeLightbox();
            }
        });
    }
});
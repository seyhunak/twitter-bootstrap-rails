require 'bootstrap_upgrade/to5'

module BootstrapUpgrade
  # Finds Bootstrap 5 markup, Sass and JavaScript that changes in Bootstrap 6,
  # following the upstream migration skill
  # (npx skills add twbs/bootstrap --skill bootstrap-v5-v6-migration).
  module To6
    SKILL_COMMAND = "npx skills add twbs/bootstrap --skill bootstrap-v5-v6-migration".freeze
    GUIDE_URL = "https://getbootstrap.com/docs/6.0/guides/migration/".freeze

    BREAKPOINTS = { "sm" => "sm", "md" => "md", "lg" => "lg", "xl" => "xl", "xxl" => "2xl" }.freeze
    THEMES = %w[primary secondary success danger warning info].freeze
    FONT_SIZES = { "1" => "4xl", "2" => "3xl", "3" => "2xl", "4" => "xl", "5" => "lg", "6" => "md" }.freeze
    RENAMED_COMPONENTS = { "modal" => "dialog", "offcanvas" => "drawer", "dropdown" => "menu" }.freeze
    # v5 opacity utilities. v6 has them in steps of 10, so 25 and 75 have no exact match.
    OPACITIES = { "bg" => "bg-opacity", "text" => "fg-opacity", "border" => "border-opacity",
                  "link" => "link", "link-underline" => "underline-opacity" }.freeze
    # Classes that take a breakpoint as a suffix in v5 (navbar-expand-lg).
    SUFFIXED = %w[container navbar-expand offcanvas table-responsive list-group-horizontal vstack hstack col].freeze

    CLASSES = {
      "modal" => "dialog on a <dialog> element",
      "modal-dialog" => "nothing (remove the wrapper; use one <dialog class=\"dialog\">)",
      "modal-dialog-centered" => "nothing (remove the wrapper; use one <dialog class=\"dialog\">)",
      "modal-dialog-scrollable" => "dialog-scrollable",
      "modal-content" => "nothing (remove the wrapper; use one <dialog class=\"dialog\">)",
      "offcanvas" => "drawer on a <dialog> element",
      "dropdown" => "nothing (remove the wrapper; the toggle and .menu are siblings)",
      "dropdown-menu" => "menu",
      "dropdown-item" => "menu-item",
      "dropdown-divider" => "menu-divider",
      "dropdown-header" => "menu-header",
      "dropdown-toggle" => "nothing (the menu toggle needs no class)",
      "dropdown-toggle-split" => "nothing (remove it)",
      "dropdown-item-text" => "menu-text",
      "dropdown-menu-dark" => "data-bs-theme=\"dark\"",
      "dropdown-center" => "nothing (data-bs-placement=\"bottom\" on the toggle)",
      "dropup" => "nothing (data-bs-placement=\"top\" on the toggle)",
      "dropup-center" => "nothing (data-bs-placement=\"top\" on the toggle)",
      "dropend" => "nothing (data-bs-placement=\"end\" on the toggle)",
      "dropstart" => "nothing (data-bs-placement=\"start\" on the toggle)",
      "text-muted" => "fg-secondary",
      "text-body" => "fg-body",
      "text-body-secondary" => "fg-secondary",
      "text-body-tertiary" => "a neutral colour (fg-1 to fg-4)",
      "text-body-emphasis" => "a neutral colour (fg-1 to fg-4)",
      "text-white" => "fg-white",
      "text-black" => "fg-black",
      "text-white-50" => "fg-white fg-opacity-50",
      "text-black-50" => "fg-black fg-opacity-50",
      "text-reset" => "fg-reset",
      "bg-body-secondary" => "bg-2",
      "bg-body-tertiary" => "bg-1",
      "bg-light" => "bg-1 or bg-2 (bg-white for a fixed light surface)",
      "bg-dark" => "bg-black, or data-bs-theme=\"dark\" with bg-body",
      "link-light" => "fg-white",
      "link-dark" => "fg-black",
      "link-body-emphasis" => "theme-inverse (or fg-body for no hover colour)",
      "link-underline" => "nothing (remove it)",
      "alert-dismissible" => "nothing (a btn-close inside the alert is enough)",
      "ratio" => "nothing (ratio-16x9 and the others work alone)",
      "spinner-border-sm" => "spinner-sm",
      "spinner-grow-sm" => "spinner-sm",
      "form-select" => "form-control (on the select)",
      "form-select-sm" => "form-control-sm",
      "form-select-lg" => "form-control-lg",
      "form-check" => "form-field",
      "form-check-input" => "check or radio (on the input)",
      "form-check-label" => "nothing (a plain label)",
      "form-switch" => "a switch wrapper around the input",
      "needs-validation" => "data-bs-validate on the form",
      "was-validated" => "nothing (:user-invalid handles it)",
      "has-validation" => "nothing (remove it)",
      "clearfix" => "d-flow-root",
      "lh-base" => "lh-md",
      "lead" => "fs-* and fw-* utilities",
      "placeholder-glow" => "placeholder-pulse (or placeholder-wave)",
      "btn-close-white" => "nothing (set the text colour instead)",
      "card-link" => "a plain link",
      "accordion-button" => "nothing (put the title in summary.accordion-header)",
      "accordion-collapse" => "nothing (use details.accordion-item)",
      "navbar-collapse" => "a <dialog class=\"drawer\"> (navbars open as a drawer)",
      "navbar-light" => "nothing (remove it)",
      "navbar-dark" => "nothing (use data-bs-theme=\"dark\")",
      "carousel-control-prev" => "btn-icon with data-bs-slide=\"prev\"",
      "carousel-control-next" => "btn-icon with data-bs-slide=\"next\"",
      "carousel-control-prev-icon" => "carousel-icon-prev",
      "carousel-control-next-icon" => "carousel-icon-next",
      "carousel-caption" => "your own markup",
      "carousel-dark" => "data-bs-theme=\"dark\""
    }.freeze

    # As To5::COMMON_WORDS.
    COMMON_WORDS = %w[lead clearfix ratio].freeze

    # [pattern, block turning the match into its replacement, example for docs]
    CLASS_PATTERNS = [
      [/\Amodal-(header|body|footer|title|sm|lg|xl|fullscreen)\z/, ->(m) { "dialog-#{m[1]}" }, "modal-body becomes dialog-body"],
      [/\Aoffcanvas-(header|body|title|start|end|top|bottom)\z/, ->(m) { "drawer-#{m[1]}" }, "offcanvas-start becomes drawer-start"],
      [/\Adropdown-menu-(?:(sm|md|lg|xl|xxl)-)?(start|end)\z/,
       ->(m) { %{nothing (data-bs-placement="#{"#{BREAKPOINTS[m[1]]}:" if m[1]}bottom-#{m[2]}" on the toggle)} },
       "dropdown-menu-end becomes data-bs-placement=\"bottom-end\" on the toggle"],
      [/\Amodal-fullscreen-(sm|md|lg|xl|xxl)-down\z/,
       ->(m) { "#{BREAKPOINTS[m[1]]}-down:dialog-fullscreen" }, "modal-fullscreen-sm-down becomes sm-down:dialog-fullscreen"],
      [/\A(#{OPACITIES.keys.join('|')})-opacity-(\d+)(-hover)?\z/,
       ->(m) { To6.opacity_replacement(m[1], m[2].to_i, m[3] ? "hover:" : "") },
       "link-opacity-50 and link-underline-opacity-50 become link-50 and underline-opacity-50"],
      # Only the utilities v5 documents a hover state for: table-hover and icon-link-hover stay.
      [/\A(opacity-\d+|link-offset-\d)-hover\z/,
       ->(m) { "hover:#{To6.class_replacement(m[1])}" }, "opacity-50-hover becomes hover:opacity-50"],
      [/\Abtn-(outline-)?(#{THEMES.join('|')})\z/,
       ->(m) { "btn-#{m[1] ? 'outline' : 'solid'} theme-#{m[2]}" }, "btn-primary and btn-outline-primary become btn-solid theme-primary and btn-outline theme-primary"],
      [/\Aalert-(#{THEMES.join('|')})\z/, ->(m) { "alert theme-#{m[1]}" }, "alert-info becomes alert theme-info"],
      [/\Atext-bg-(#{THEMES.join('|')})\z/, ->(m) { "bg-#{m[1]} fg-contrast-#{m[1]}" }, "text-bg-warning becomes bg-warning fg-contrast-warning"],
      [/\Atext-(#{THEMES.join('|')})\z/, ->(m) { "fg-#{m[1]}" }, "text-danger becomes fg-danger"],
      [/\A(?:link|table|list-group-item)-(#{THEMES.join('|')})\z/, ->(m) { "theme-#{m[1]}" },
       "link-danger and table-success become theme-danger and theme-success"],
      [/\A(bg|border)-(#{THEMES.join('|')})-subtle\z/, ->(m) { "#{m[1]}-subtle-#{m[2]}" }, "bg-info-subtle becomes bg-subtle-info"],
      [/\Atext-(#{THEMES.join('|')})-emphasis\z/, ->(m) { "fg-emphasis-#{m[1]}" }, "text-info-emphasis becomes fg-emphasis-info"],
      [/\A(?:btn|btn-outline|alert|text|text-bg|table|list-group-item|border|link-underline)-(light|dark)\z|\A(?:bg|border)-(?:light|dark)-subtle\z|\Atext-(?:light|dark)-emphasis\z/,
       ->(_) { "a neutral surface, a colour mode or theme-inverse (v6 has no theme-light or theme-dark)" },
       "btn-light and text-dark become a neutral surface, a colour mode or theme-inverse"],
      [/\Afs-([1-6])\z/, ->(m) { "fs-#{FONT_SIZES[m[1]]}" }, "fs-1 and fs-6 become fs-4xl and fs-md"],
      [/\Adisplay-[1-6]\z/, ->(_) { "fs-* and fw-* utilities" }, "display-1 becomes fs-* and fw-* utilities"],
      [/\Am(h|w)-(.+)\z/, ->(m) { "max-#{m[1]}-#{m[2]}" }, "mw-100 becomes max-w-100"],
      [/\Alink-(offset|underline)(-.+)?\z/,
       ->(m) { "underline#{m[1] == 'offset' ? '-offset' : ''}#{m[2]}" }, "link-offset-2 becomes underline-offset-2"],
      [/\Am[tbsexy]?-n\d\z/, ->(_) { "ms--1, ms--2, me--1, me--2 or your own style" }, "mt-n1 becomes ms--1 / me--1 or your own style"],
      [/\A(#{SUFFIXED.join('|')})-(sm|md|lg|xl|xxl)\z/,
       ->(m) { "#{BREAKPOINTS[m[2]]}:#{To6.class_replacement(m[1])}" }, "navbar-expand-lg becomes lg:navbar-expand"],
      [/\A([a-z][\w-]*?)-print-([\w-]+)\z/,
       ->(m) { "print:#{To6.class_replacement("#{m[1]}-#{m[2]}")}" }, "d-print-none becomes print:d-none"],
      [/\A([a-z][\w-]*?)-(sm|md|lg|xl|xxl)-([\w-]+)\z/,
       ->(m) { "#{BREAKPOINTS[m[2]]}:#{To6.class_replacement("#{m[1]}-#{m[3]}")}" },
       "col-md-6 and d-xxl-none become md:col-6 and 2xl:d-none"]
    ].freeze

    TOGGLE = /(?:data-bs-|\bbs[_-])(toggle|dismiss)["']?\s*(?:=>|=|:)\s*(["'])(#{RENAMED_COMPONENTS.keys.join('|')})\2/

    # [pattern, replacement, example for docs]. Applied to every scanned file.
    LINE_PATTERNS = [
      [/(?:data-bs-|\bbs[_-])ride(?![\w-])/, %{data-bs-autoplay="true" (carousels no longer start on their own)}],
      [/@import\s+(["'])bootstrap/, %{@use "bootstrap/scss/bootstrap" (add `as *` to keep v5 names)}],
      [/\bbootstrap\.(?:Modal|Offcanvas|Dropdown)\b/, "import { Dialog, Drawer, Menu } from Bootstrap's module build"],
      [/\bpopperConfig\b/, "floatingConfig"],
      [/@popperjs\/core/, "@floating-ui/dom"],
      [/--bs-[\w-]+-rgb\b/, "color-mix(in oklab, var(--bs-…), transparent N%)"]
    ].freeze

    # Files whose class attributes and shorthand are read for class names.
    MARKUP_EXTENSIONS = %w[.erb .haml .slim .rb .html].freeze

    module_function

    # Returns [{ :line, :found, :replacement }, ...] for a file's contents.
    def scan(text, extension)
      text.each_line.with_index(1).flat_map do |line, number|
        scan_line(line, extension).map { |found, replacement| { :line => number, :found => found, :replacement => replacement } }
      end
    end

    def scan_line(line, extension)
      classes = MARKUP_EXTENSIONS.include?(extension) ? To5.class_names(line, extension) : []
      renamed = classes.map { |name| [name, replacement_for(name)] }.select(&:last)

      toggles = line.scan(TOGGLE).map do |attribute, _quote, value|
        [%{data-bs-#{attribute}="#{value}"}, %{data-bs-#{attribute}="#{RENAMED_COMPONENTS[value]}"}]
      end

      other = LINE_PATTERNS.flat_map do |pattern, replacement|
        matches = []
        line.scan(pattern) { matches << [Regexp.last_match(0).sub(/\Abs[_-]/, "data-bs-"), replacement] }
        matches
      end

      renamed + toggles + other
    end

    def replacement_for(name)
      return CLASSES[name] if CLASSES.key?(name)

      CLASS_PATTERNS.each do |pattern, replacement, _example|
        match = pattern.match(name)
        return replacement.call(match) if match
      end
      nil
    end

    # nil when v6 keeps the class as it is (bg-opacity-50).
    def opacity_replacement(property, value, state)
      if property == "link-underline" && value.zero?
        return state.empty? ? "text-decoration-none" : "your own hover style"
      end

      steps = (value % 10).zero? ? [value] : [value - value % 10, value - value % 10 + 10]
      names = steps.map { |step| "#{state}#{OPACITIES[property]}-#{step}" }
      names.join(" or ") unless names == ["#{property}-opacity-#{value}"]
    end

    # The v6 name for a class when it is a plain rename, otherwise the class itself.
    # Used under a breakpoint prefix, where a sentence would make no sense.
    def class_replacement(name)
      replacement = RENAMED_COMPONENTS[name] || replacement_for(name)
      replacement && replacement.match?(/\A[\w:-]+\z/) ? replacement : name
    end
  end
end

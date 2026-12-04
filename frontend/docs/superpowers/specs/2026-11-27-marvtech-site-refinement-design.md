# Marvtech Website Refinement Design

## Intent

Refine the existing Marvtech website into a modern, premium company-profile experience without replacing its content, purpose, branding, or asset library. The visual direction should feel polished and professional, with restrained motion and an Africa-focused technology story inspired by the editorial clarity of the Jumia Group site rather than copied from it.

## Current State

- `template/index.html` is the only developed page.
- About, Products, Contact, Blog, and Signup currently exist as empty placeholder files.
- The site uses plain HTML and CSS, one Google Font, no JavaScript, and local gadget/lifestyle images.
- Existing sections are Hero, Who We Are, Mission & Vision, Why Choose Us, Featured Products, and Footer.
- Existing uncommitted edits in `template/index.html` and `static/css/style.css` must be preserved.

## Goals

- Keep all existing written content and the existing Marvtech logo and imagery.
- Move the navigation into the hero, with the logo on the left and navigation links aligned to the right.
- Make the navigation sticky, transparent over the hero, and a restrained black/navy glass surface after scrolling.
- Add an accessible animated mobile menu.
- Establish a premium black, midnight-blue, electric-blue, cool-white, and neutral-gray visual system.
- Improve typography, spacing, grid consistency, responsive behavior, focus states, image presentation, and visual hierarchy.
- Add lightweight hero entrance, scroll-reveal, and hover animations using CSS and vanilla JavaScript.
- Respect `prefers-reduced-motion` and keep animation limited to opacity and transforms.
- Improve image loading and semantic/accessibility details without changing the site's meaning.

## Non-Goals

- Do not rewrite or remove existing marketing copy.
- Do not invent content for the empty placeholder pages.
- Do not add a framework or heavy animation library.
- Do not copy About Jumia's layout, assets, or branding.
- Do not add shopping functionality, forms, authentication, or backend behavior.

## Design Direction

### Color

- Near-black for the strongest surfaces and footer.
- Midnight navy as the main brand surface.
- Bright but controlled blue as the interaction/accent color.
- Cool white and pale blue-gray for page and card surfaces.
- Existing cream, beige, dusty-blue, orange, and duplicate dark tokens will be consolidated into semantic CSS variables.

### Typography

- Use a modern display sans-serif for headings and a highly readable sans-serif for body text.
- Use a fluid type scale, balanced heading wraps, readable line lengths, and generous body line height.
- Load only the required Google Font weights with `display=swap` behavior.

### Navigation and Hero

- Navigation sits at the top of the hero and remains sticky while scrolling.
- Desktop: logo left, links right, visible active state, polished focus and hover states.
- Mobile: accessible menu button, animated panel, keyboard-operable links, correct `aria-expanded` state, and menu closure after selection.
- Hero content remains centered and keeps both floating product images, with a subtle blue glow and a short staged entrance sequence.

### Sections

- Preserve the current section order and all copy.
- Give Who We Are a refined three-card editorial grid.
- Present Mission & Vision as two strong contrasting panels.
- Keep Why Choose Us image-led, with consistent aspect ratios and refined hover movement.
- Retain the featured-product fan composition while improving image labels, spacing, and responsive behavior.
- Refine the footer with clearer grouping, interactive states, and better mobile stacking.

### Motion

- Hero entrance: 500–700ms opacity/translate sequence with a short stagger.
- Section reveals: IntersectionObserver adds a reveal state once, using 450–650ms transitions.
- Cards/images: 250–350ms lift, shadow, and subtle scale on hover/focus-capable devices.
- Navigation: 300–400ms background, shadow, and mobile-panel transitions.
- Reduced motion: render all content immediately and disable non-essential transforms and smooth scrolling.

## Accessibility and Performance

- Add a skip link and a semantic main-content target.
- Preserve logical heading order and meaningful image alternatives; decorative images remain hidden from assistive technology.
- Add visible `:focus-visible` treatment and minimum 44px mobile navigation targets.
- Prevent sticky navigation from obscuring focused or anchored content.
- Add explicit image dimensions or aspect ratios and lazy-load below-the-fold images.
- Use no third-party JavaScript and avoid layout-triggering animations.

## Responsive Strategy

- Small mobile: 375px baseline, one-column cards, contained hero imagery, full-width mobile menu.
- Tablet: 768px baseline, two-column content where appropriate.
- Desktop: 1024px and 1440px checks, consistent max-width container and four-column Why Choose Us grid.
- Prevent horizontal overflow at every breakpoint.

## Approaches Considered

1. **Integrated glass navigation — selected.** Best balance of premium presentation, hero integration, and usability.
2. **Floating capsule navigation.** More distinctive, but risks feeling detached and cramped with four links.
3. **Full-width solid navigation.** Clear and reliable, but visually heavier and less integrated with the hero.

## Validation

- Check HTML/CSS/JavaScript syntax and local asset references.
- Verify layouts at 375px, 768px, 1024px, and 1440px.
- Verify keyboard focus, mobile-menu state, scroll behavior, and reduced-motion behavior.
- Confirm no existing content is removed or rewritten.

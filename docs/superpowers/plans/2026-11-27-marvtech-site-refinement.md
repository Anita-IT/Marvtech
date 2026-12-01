# Marvtech Site Refinement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refine the existing Marvtech company-profile page into a premium, responsive black-and-blue experience with integrated navigation, accessible mobile behavior, and restrained motion.

**Architecture:** Keep the existing plain HTML/CSS structure and add one focused vanilla-JavaScript file for navigation and reveal behavior. HTML owns semantic content and state hooks, CSS owns the complete visual and responsive system, and JavaScript only toggles documented classes and ARIA state.

**Tech Stack:** HTML5, CSS3, vanilla JavaScript, Google Fonts, local image assets

**Spec:** `docs/superpowers/specs/2026-11-27-marvtech-site-refinement-design.md`

## Global Constraints

- Preserve every existing section and all existing marketing copy.
- Preserve the Marvtech logo and existing local image library.
- Do not add a framework, package dependency, or third-party animation library.
- Use near-black, midnight navy, controlled blue, cool white, and neutral gray semantic CSS variables.
- Animate only `transform` and `opacity` for content motion; keep durations between 250ms and 700ms.
- Respect `prefers-reduced-motion` and render all content immediately when it is enabled.
- Do not add content to the empty About, Products, Contact, Blog, or Signup placeholder files.
- Preserve all pre-existing uncommitted work and avoid unrelated edits.

## File Structure

- Modify `template/index.html` — semantic page structure, integrated navigation, mobile-menu control, animation hooks, accessible image metadata, and script loading.
- Replace/refine `static/css/style.css` — tokens, typography, layout, navigation/hero styling, component states, animations, responsive behavior, and reduced-motion handling.
- Create `static/js/main.js` — sticky navigation state, accessible mobile-menu state, IntersectionObserver reveal behavior, and defensive no-JavaScript-safe initialization.
- Create `tests/site-smoke.sh` — dependency-free structural, asset-reference, and JavaScript syntax checks.

## Review Focus

- JavaScript unavailable: navigation links and all content remain visible and usable on desktop; mobile receives a readable fallback.
- Reduced motion enabled: no entrance/reveal content remains hidden and smooth scrolling is disabled.
- Keyboard-only use: skip link, menu button, navigation links, footer links, and focus states are reachable and visible.
- Narrow viewport at 375px: no horizontal overflow, hero decoration stays contained, and all card grids become one column.
- Repeated rapid mobile-menu toggles or resizing: `aria-expanded`, visual state, body scroll lock, and desktop navigation remain synchronized.

---

### Task 1: Semantic Navigation and Hero Structure

**Files:**
- Modify: `template/index.html`
- Create: `tests/site-smoke.sh`

**Interfaces:**
- Consumes: Existing Marvtech copy, page sections, navigation destinations, logo, and hero images.
- Produces: `.site-header`, `.site-nav`, `.nav-toggle`, `.nav-links`, `.hero-content`, `[data-reveal]`, `#main-content`, and `static/js/main.js` loading hooks used by Tasks 2 and 3.

- [ ] **Step 1: Create the structural smoke test**

Add assertions that `template/index.html` contains one `h1`, a `#main-content` target, a skip link, a button with `aria-controls="primary-navigation"`, the `#primary-navigation` element, a deferred `../static/js/main.js` script, and every local `src`/`href` asset resolves from the HTML file.

- [ ] **Step 2: Run the smoke test and verify the new requirements fail**

Run: `bash tests/site-smoke.sh`

Expected: FAIL because the skip link, mobile menu semantics, main target, and JavaScript file do not exist yet.

- [ ] **Step 3: Refactor the header into the hero without changing content**

Move the header inside the hero, add the skip link, convert the logo group to an accessible home/brand link, add the mobile menu button and three-line icon, preserve all current navigation labels/destinations, and wrap the page sections in a semantic `main#main-content` without changing their order or wording.

- [ ] **Step 4: Add progressive-enhancement and reveal hooks**

Add `class="no-js"` to the root element, load `../static/js/main.js` with `defer`, add `data-reveal` to section headings/cards/groups, add explicit image `width`/`height` from known asset dimensions, and add `loading="lazy"`/`decoding="async"` only to below-the-fold images.

- [ ] **Step 5: Correct inaccurate image alternatives without changing marketing copy**

Make each meaningful image alternative match the represented product or service image, and keep both hero decoration images empty/hidden from assistive technology.

- [ ] **Step 6: Run the structural smoke test**

Run: `bash tests/site-smoke.sh`

Expected: HTML structural and asset checks PASS; JavaScript existence/syntax check remains pending until Task 3.

- [ ] **Step 7: Review the task diff**

Run: `git diff --check && git diff -- template/index.html tests/site-smoke.sh`

Expected: no whitespace errors; all original copy remains present.

### Task 2: Premium Black-and-Blue Visual System

**Files:**
- Modify: `static/css/style.css`
- Test: `tests/site-smoke.sh`

**Interfaces:**
- Consumes: The HTML classes and data attributes produced by Task 1.
- Produces: `.is-scrolled`, `.is-open`, `.is-visible`, and `.menu-open` visual states consumed by Task 3.

- [ ] **Step 1: Extend the smoke test with CSS contract checks**

Assert that CSS defines semantic color/font/spacing/motion variables, the four JavaScript state selectors, `:focus-visible`, `@media (prefers-reduced-motion: reduce)`, and breakpoints covering tablet and mobile layouts.

- [ ] **Step 2: Run the smoke test and verify CSS contract checks fail**

Run: `bash tests/site-smoke.sh`

Expected: FAIL for the missing token and interaction-state selectors.

- [ ] **Step 3: Replace the token and typography foundation**

Use `Manrope` for headings and `Inter` for body text, define semantic near-black/midnight/blue/surface/text/border/shadow tokens plus an 8px-based spacing scale, add global line-height, selection, smooth-scroll, focus-visible, image, link, and container defaults.

- [ ] **Step 4: Style the integrated navigation and hero**

Place the header over the hero with logo left and links right; apply transparent initial styling, black/navy glass styling under `.is-scrolled`, active-link treatment, accessible hover/focus states, mobile menu panel transitions, a subtle blue hero glow, and staged hero content/product-image entrances.

- [ ] **Step 5: Refine every existing section**

Restyle Who We Are, Mission & Vision, Why Choose Us, Featured Products, and Footer using consistent containers, spacing, radii, shadows, card borders, image ratios, headings, and restrained black/blue contrast while retaining the existing section order and content.

- [ ] **Step 6: Add interaction and reveal states**

Define `[data-reveal]` initial/final states, 30–50ms card stagger variables, card/image/link hover states for hover-capable devices, and stable active/pressed states that do not cause surrounding layout shifts.

- [ ] **Step 7: Add responsive and reduced-motion rules**

Cover 1024px, 768px, and 700px-or-lower behavior; ensure 375px uses one-column cards and a contained hero; ensure reduced motion removes transforms/transitions and makes all reveal elements visible.

- [ ] **Step 8: Run CSS contract and structural checks**

Run: `bash tests/site-smoke.sh && git diff --check`

Expected: PASS with no whitespace errors.

### Task 3: Navigation and Scroll Animation Behavior

**Files:**
- Create: `static/js/main.js`
- Modify: `tests/site-smoke.sh`

**Interfaces:**
- Consumes: `.site-header`, `.nav-toggle`, `#primary-navigation`, `[data-reveal]`, and CSS states from Tasks 1–2.
- Produces: synchronized `.is-scrolled`, `.is-open`, `.is-visible`, and `.menu-open` states plus `aria-expanded` updates.

- [ ] **Step 1: Extend the smoke test with JavaScript behavior contracts**

Assert the script removes `no-js`, references `prefers-reduced-motion`, uses `IntersectionObserver`, updates `aria-expanded`, handles `Escape`, and closes the mobile menu on navigation-link selection and desktop resize.

- [ ] **Step 2: Run the smoke test and verify JavaScript checks fail**

Run: `bash tests/site-smoke.sh`

Expected: FAIL because `static/js/main.js` does not yet implement the required behavior.

- [ ] **Step 3: Implement navigation state**

Create small functions `setHeaderState()`, `setMenuState(open)`, and `closeMenu()`; update the header after the page scrolls beyond 24px; synchronize `aria-expanded`, `.is-open`, and `body.menu-open`; close on link click, `Escape`, and resize above 768px.

- [ ] **Step 4: Implement reveal behavior**

If reduced motion is enabled or `IntersectionObserver` is unavailable, mark all reveal elements visible immediately. Otherwise observe once with a small positive threshold and add `.is-visible` before unobserving each element.

- [ ] **Step 5: Run JavaScript syntax and behavior-contract checks**

Run: `node --check static/js/main.js && bash tests/site-smoke.sh`

Expected: PASS.

- [ ] **Step 6: Review the interaction diff**

Run: `git diff --check && git diff -- static/js/main.js tests/site-smoke.sh`

Expected: no whitespace errors and no third-party dependencies.

### Task 4: Responsive, Accessibility, and Performance Verification

**Files:**
- Modify if needed: `template/index.html`
- Modify if needed: `static/css/style.css`
- Modify if needed: `static/js/main.js`
- Modify if needed: `tests/site-smoke.sh`

**Interfaces:**
- Consumes: Completed page structure, styles, and interaction states from Tasks 1–3.
- Produces: A validated single-page Marvtech experience with documented remaining follow-up work.

- [ ] **Step 1: Run the full automated checks**

Run: `bash tests/site-smoke.sh && node --check static/js/main.js && git diff --check`

Expected: all commands exit 0.

- [ ] **Step 2: Serve the site locally**

Run: `python3 -m http.server 8000`

Expected: `template/index.html` and all local assets return HTTP 200 from the project root.

- [ ] **Step 3: Inspect desktop layouts**

Check 1024px and 1440px widths for integrated/sticky navigation, hero balance, section spacing, four-column Why Choose Us cards, featured-product fan composition, and footer alignment.

- [ ] **Step 4: Inspect tablet and mobile layouts**

Check 768px and 375px widths for menu operation, single-column content at 375px, no horizontal overflow, contained hero decoration, readable line lengths, 44px navigation targets, and unobscured content.

- [ ] **Step 5: Inspect keyboard and reduced-motion behavior**

Verify skip-link visibility, logical tab order, visible focus, menu button state, Escape closure, immediate reveal under reduced motion, and absence of smooth scrolling under reduced motion.

- [ ] **Step 6: Fix only verified defects and rerun checks**

Apply targeted fixes in the owning file, then rerun `bash tests/site-smoke.sh && node --check static/js/main.js && git diff --check` until all pass.

- [ ] **Step 7: Review final scope and repository state**

Run: `git status --short && git diff --stat && git diff -- template/index.html static/css/style.css static/js/main.js tests/site-smoke.sh`

Expected: only the approved design/plan documents and intended website/test files are changed; empty placeholder pages remain untouched.

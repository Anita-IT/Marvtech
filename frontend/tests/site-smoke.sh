#!/usr/bin/env bash

set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python_bin="${PYTHON:-$project_root/../backend/.venv/bin/python}"
if [[ -z "${PYTHON:-}" && ! -x "$python_bin" ]]; then
    python_bin=python3
fi

PYTHONDONTWRITEBYTECODE=1 "$python_bin" - "$project_root" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
from urllib.parse import unquote, urljoin, urlsplit


class SiteParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.h1_count = 0
        self.ids = set()
        self.skip_link = False
        self.menu_button = False
        self.script_hook = False
        self.about_href = None
        self.inside_hero = False
        self.header_inside_hero = False
        self.who_visual = False
        self.who_image = False
        self.local_references = []

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        element_id = attributes.get("id")
        if element_id:
            self.ids.add(element_id)

        if tag == "h1":
            self.h1_count += 1

        classes = attributes.get("class", "").split()
        if tag == "section" and "hero" in classes:
            self.inside_hero = True

        if tag == "header" and "site-header" in classes and self.inside_hero:
            self.header_inside_hero = True

        if tag == "a" and "skip-link" in classes and attributes.get("href") == "#main-content":
            self.skip_link = True

        if tag == "a" and "nav-section-link" in classes:
            self.about_href = attributes.get("href")

        if tag == "button" and attributes.get("aria-controls") == "primary-navigation":
            self.menu_button = True

        if "who-we-are-visual" in classes:
            self.who_visual = True

        if (
            tag == "img"
            and "who-we-are-image" in classes
            and unquote(attributes.get("src", "")) == "/static/image/removed background.png"
            and attributes.get("alt")
        ):
            self.who_image = True

        if tag == "script" and attributes.get("src") == "/static/js/main.js" and "defer" in attributes:
            self.script_hook = True

        for attribute in ("src", "href"):
            reference = attributes.get(attribute)
            if not reference or reference.startswith(("http://", "https://", "mailto:", "tel:")):
                continue
            self.local_references.append(reference)

    def handle_endtag(self, tag):
        if tag == "section" and self.inside_hero:
            self.inside_hero = False


class ContactPageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.body_classes = set()
        self.stylesheet = False
        self.script = False
        self.current_page_href = None
        self.form = False
        self.labels = set()
        self.controls = {}
        self.submit_button = False

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        if tag == "body":
            self.body_classes.update(attributes.get("class", "").split())
        if tag == "link" and attributes.get("rel") == "stylesheet":
            self.stylesheet = attributes.get("href") == "/static/css/style.css"
        if tag == "script" and attributes.get("src") == "/static/js/main.js":
            self.script = "defer" in attributes
        if tag == "a" and attributes.get("aria-current") == "page":
            self.current_page_href = attributes.get("href")
        classes = attributes.get("class", "").split()
        if tag == "form" and "contact-form" in classes:
            self.form = True
        if tag == "label" and attributes.get("for"):
            self.labels.add(attributes["for"])
        if tag in ("input", "textarea") and attributes.get("id"):
            control_type = attributes.get("type", "textarea" if tag == "textarea" else "text")
            self.controls[attributes["id"]] = {
                "type": control_type,
                "required": "required" in attributes,
            }
        if tag == "button" and attributes.get("type") == "submit":
            self.submit_button = True


root = Path(sys.argv[1])
sys.path.insert(0, str(root.parent / "backend"))
from app import create_app

app = create_app()
app.testing = True
client = app.test_client()

errors = []
article_urls = [f"/blog/{path.name}" for path in sorted((root / "templates" / "blog").glob("*.html"))]
pages = {}
for url in ["/", "/contact", "/blog", *article_urls]:
    response = client.get(url)
    if response.status_code != 200:
        raise SystemExit(f"Expected {url} to return 200, got {response.status_code}")
    html = response.get_data(as_text=True)
    page = SiteParser()
    page.feed(html)
    pages[url] = page
    if html.count('class="site-header"') != 1 or html.count('class="site-footer"') != 1:
        errors.append(f"{url}: expected one shared header and footer")
    if html.count('class="skip-link"') != 1 or "main-content" not in page.ids:
        errors.append(f"{url}: expected one skip link and its #main-content target")
    if 'class="no-js"' not in html or 'name="viewport"' not in html or not page.script_hook:
        errors.append(f"{url}: missing shared viewport, JavaScript, or fallback")
    if url.startswith("/blog"):
        if 'class="blog-page"' not in html or "/static/css/blog.css" not in page.local_references:
            errors.append(f"{url}: missing shared blog styling")
        if ("/static/js/blog.js" in page.local_references) != (url == "/blog"):
            errors.append(f"{url}: blog search script belongs on the listing")

if not article_urls or not set(article_urls).issubset(pages["/blog"].local_references):
    errors.append("the blog listing must link to every article")
if client.get("/blog/missing-article.html").status_code != 404:
    errors.append("a missing article must return 404")

parser = pages["/"]
if parser.h1_count != 1:
    errors.append(f"expected exactly one h1, found {parser.h1_count}")
if "main-content" not in parser.ids:
    errors.append("missing #main-content")
if "primary-navigation" not in parser.ids:
    errors.append("missing #primary-navigation")
if not parser.skip_link:
    errors.append("missing skip link to #main-content")
if not parser.menu_button:
    errors.append("missing navigation button with aria-controls=primary-navigation")
if not parser.script_hook:
    errors.append("missing deferred /static/js/main.js script hook")
if parser.about_href != "/#who-we-are-title":
    errors.append("About must link to the Who We Are section on the homepage")
if parser.header_inside_hero:
    errors.append("fixed site header must not be trapped inside the hero stacking context")
if parser.who_visual:
    errors.append("Who We Are section must not include an image container")
if not parser.who_image:
    errors.append("Who We Are section must place the selected image beside its text")

contact_parser = ContactPageParser()
contact_parser.feed(client.get("/contact").get_data(as_text=True))
if "contact-page" not in contact_parser.body_classes:
    errors.append("contact page must use the contact-page body class")
if not contact_parser.stylesheet:
    errors.append("contact page must load the shared stylesheet")
if not contact_parser.script:
    errors.append("contact page must load the deferred shared script")
if contact_parser.current_page_href != "/contact":
    errors.append("contact page navigation must identify Contact as the current page")
if not contact_parser.form:
    errors.append("contact page must include a contact form")

expected_contact_controls = {
    "full-name": {"type": "text", "required": True},
    "email": {"type": "email", "required": True},
    "phone": {"type": "tel", "required": False},
    "subject": {"type": "text", "required": True},
    "message": {"type": "textarea", "required": True},
}
for control_id, expected in expected_contact_controls.items():
    if contact_parser.controls.get(control_id) != expected:
        errors.append(f"contact form field #{control_id} is missing or has incorrect validation")
    if control_id not in contact_parser.labels:
        errors.append(f"contact form field #{control_id} must have an associated label")
if not contact_parser.submit_button:
    errors.append("contact form must include a submit button")

checked_paths = set(pages)
for url, page in pages.items():
    for reference in page.local_references:
        target = urlsplit(urljoin(url, reference))
        if target.path not in checked_paths:
            checked_paths.add(target.path)
            if client.get(target.path).status_code != 200:
                errors.append(f"{url}: broken local reference {reference}")
        if target.fragment and (target.path not in pages or target.fragment not in pages[target.path].ids):
            errors.append(f"{url}: missing link target {reference}")

css_path = root / "static" / "css" / "style.css"
css = css_path.read_text(encoding="utf-8")
css_contracts = {
    "semantic near-black token": "--color-ink:",
    "semantic midnight token": "--color-navy:",
    "semantic blue token": "--color-blue:",
    "semantic surface token": "--color-surface:",
    "semantic text token": "--color-text:",
    "semantic border token": "--color-border:",
    "heading font token": "--font-heading:",
    "body font token": "--font-body:",
    "spacing token": "--space-1:",
    "motion token": "--duration-fast:",
    "scrolled navigation state": ".is-scrolled",
    "open navigation state": ".is-open",
    "visible reveal state": ".is-visible",
    "body menu state": ".menu-open",
    "keyboard focus style": ":focus-visible",
    "reduced motion support": "prefers-reduced-motion: reduce",
    "desktop/tablet breakpoint": "max-width: 1024px",
    "tablet/mobile breakpoint": "max-width: 768px",
    "small mobile breakpoint": "max-width: 700px",
}

for label, marker in css_contracts.items():
    if marker not in css:
        errors.append(f"missing CSS contract: {label}")

brand_rule = re.search(r"\.site-brand\s*\{(?P<body>[^}]*)\}", css, re.DOTALL)
if not brand_rule or "position: relative;" not in brand_rule.group("body") or "z-index: 2;" not in brand_rule.group("body"):
    errors.append("site brand must remain above the open mobile navigation panel")

who_section_rule = re.search(r"\.who-we-are-section\s*\{(?P<body>[^}]*)\}", css, re.DOTALL)
who_section_css = who_section_rule.group("body") if who_section_rule else ""
if not re.search(r"\bmargin-block-end\s*:\s*var\(--space-5\)\s*;", who_section_css):
    errors.append("Who We Are section must keep its spacing below the section")
if not re.search(r"\bpadding-block\s*:\s*var\(--space-5\)\s*;", who_section_css):
    errors.append("Who We Are section must use the shared vertical spacing")

desktop_heading_rule = re.search(
    r"@media\s*\(min-width\s*:\s*769px\)\s*\{\s*\.who-we-are-heading\s*\{(?P<body>[^}]*)\}",
    css,
)
desktop_heading_css = desktop_heading_rule.group("body") if desktop_heading_rule else ""
if not re.search(r"\bpadding-block-start\s*:\s*var\(--space-6\)\s*;", desktop_heading_css):
    errors.append("Who We Are heading must have extra top padding on desktop")

if errors:
    print("Site smoke test failed:")
    for error in errors:
        print(f"- {error}")
    raise SystemExit(1)

print("Site smoke test passed: HTML structure, local references, and CSS contracts are valid.")
PY

script_path="$project_root/static/js/main.js"
if [[ ! -f "$script_path" ]]; then
    echo "Site smoke test failed: missing static/js/main.js"
    exit 1
fi

node - "$project_root" <<'JS'
const fs = require("fs");
const path = require("path");
const vm = require("vm");

class ClassList {
    constructor(initial = []) {
        this.values = new Set(initial);
    }

    add(...names) {
        names.forEach((name) => this.values.add(name));
    }

    remove(...names) {
        names.forEach((name) => this.values.delete(name));
    }

    toggle(name, force) {
        if (force === true) {
            this.values.add(name);
            return true;
        }
        if (force === false) {
            this.values.delete(name);
            return false;
        }
        if (this.values.has(name)) {
            this.values.delete(name);
            return false;
        }
        this.values.add(name);
        return true;
    }

    contains(name) {
        return this.values.has(name);
    }
}

class FakeElement {
    constructor(classes = []) {
        this.attributes = new Map();
        this.classList = new ClassList(classes);
        this.listeners = new Map();
    }

    addEventListener(type, listener) {
        const listeners = this.listeners.get(type) || [];
        listeners.push(listener);
        this.listeners.set(type, listeners);
    }

    dispatch(type, event = {}) {
        for (const listener of this.listeners.get(type) || []) {
            listener(event);
        }
    }

    setAttribute(name, value) {
        this.attributes.set(name, String(value));
    }

    getAttribute(name) {
        return this.attributes.get(name);
    }

    removeAttribute(name) {
        this.attributes.delete(name);
    }
}

function assert(condition, message) {
    if (!condition) {
        throw new Error(message);
    }
}

function createEnvironment({ reducedMotion = false, observerAvailable = true } = {}) {
    const header = new FakeElement(["site-header"]);
    const toggle = new FakeElement(["nav-toggle"]);
    const nav = new FakeElement(["site-nav"]);
    const links = Array.from({ length: 4 }, () => new FakeElement());
    const sectionLink = links[0];
    sectionLink.href = "http://localhost/#who-we-are-title";
    nav.querySelector = (selector) => selector === ".nav-section-link" ? sectionLink : null;
    const reveals = Array.from({ length: 3 }, () => new FakeElement());
    const html = new FakeElement(["no-js"]);
    const body = new FakeElement();
    const documentListeners = new Map();
    const windowListeners = new Map();
    const observerInstances = [];

    const document = {
        documentElement: html,
        body,
        querySelector(selector) {
            return {
                ".site-header": header,
                ".nav-toggle": toggle,
                "#primary-navigation": nav,
            }[selector] || null;
        },
        querySelectorAll(selector) {
            if (selector === ".nav-links a") return links;
            if (selector === "[data-reveal]") return reveals;
            return [];
        },
        getElementById(id) {
            return id === "who-we-are-title" ? reveals[0] : null;
        },
        addEventListener(type, listener) {
            const listeners = documentListeners.get(type) || [];
            listeners.push(listener);
            documentListeners.set(type, listeners);
        },
        dispatch(type, event = {}) {
            for (const listener of documentListeners.get(type) || []) listener(event);
        },
    };

    class FakeIntersectionObserver {
        constructor(callback, options) {
            this.callback = callback;
            this.options = options;
            this.observed = [];
            this.unobserved = [];
            observerInstances.push(this);
        }

        observe(element) {
            this.observed.push(element);
        }

        unobserve(element) {
            this.unobserved.push(element);
        }
    }

    const environment = {
        console,
        document,
        URL,
        location: { hash: "" },
        innerWidth: 375,
        scrollY: 0,
        matchMedia: () => ({ matches: reducedMotion }),
        requestAnimationFrame: (callback) => callback(),
        addEventListener(type, listener) {
            const listeners = windowListeners.get(type) || [];
            listeners.push(listener);
            windowListeners.set(type, listeners);
        },
        dispatch(type, event = {}) {
            for (const listener of windowListeners.get(type) || []) listener(event);
        },
    };

    if (observerAvailable) {
        environment.IntersectionObserver = FakeIntersectionObserver;
    }
    environment.window = environment;

    return { environment, header, toggle, nav, links, reveals, html, body, document, observerInstances };
}

const root = process.argv[2];
const source = fs.readFileSync(path.join(root, "static/js/main.js"), "utf8");

const standard = createEnvironment();
vm.runInNewContext(source, standard.environment);

assert(!standard.html.classList.contains("no-js"), "script should remove the no-js class");
standard.environment.location.hash = "#who-we-are-title";
standard.environment.dispatch("hashchange");
assert(standard.links[0].getAttribute("aria-current") === "location", "About should indicate the current section");
standard.environment.location.hash = "";
standard.environment.dispatch("hashchange");
assert(standard.links[0].getAttribute("aria-current") === undefined, "About should clear the current section");
standard.environment.scrollY = 25;
standard.environment.dispatch("scroll");
assert(standard.header.classList.contains("is-scrolled"), "header should change after scrolling beyond 24px");

standard.toggle.dispatch("click");
assert(standard.nav.classList.contains("is-open"), "menu should open from the toggle");
assert(standard.toggle.classList.contains("is-open"), "toggle should expose its open state");
assert(standard.toggle.getAttribute("aria-expanded") === "true", "open menu should set aria-expanded=true");
assert(standard.body.classList.contains("menu-open"), "open menu should lock body scrolling");

standard.links[0].dispatch("click");
assert(!standard.nav.classList.contains("is-open"), "selecting a navigation link should close the menu");

standard.toggle.dispatch("click");
standard.document.dispatch("keydown", { key: "Escape" });
assert(!standard.nav.classList.contains("is-open"), "Escape should close the menu");

standard.toggle.dispatch("click");
standard.environment.innerWidth = 900;
standard.environment.dispatch("resize");
assert(!standard.nav.classList.contains("is-open"), "desktop resize should close the mobile menu");
assert(standard.toggle.getAttribute("aria-expanded") === "false", "closed menu should set aria-expanded=false");

assert(standard.observerInstances.length === 1, "standard motion should create one reveal observer");
const observer = standard.observerInstances[0];
assert(observer.observed.length === standard.reveals.length, "observer should watch every reveal element");
observer.callback([{ target: standard.reveals[0], isIntersecting: true }], observer);
assert(standard.reveals[0].classList.contains("is-visible"), "intersecting content should become visible");
assert(observer.unobserved.includes(standard.reveals[0]), "revealed content should be unobserved");

const reduced = createEnvironment({ reducedMotion: true });
vm.runInNewContext(source, reduced.environment);
assert(reduced.reveals.every((element) => element.classList.contains("is-visible")), "reduced motion should reveal content immediately");
assert(reduced.observerInstances.length === 0, "reduced motion should not create a reveal observer");

const fallback = createEnvironment({ observerAvailable: false });
vm.runInNewContext(source, fallback.environment);
assert(fallback.reveals.every((element) => element.classList.contains("is-visible")), "missing IntersectionObserver should reveal content immediately");

console.log("Site interaction test passed: navigation and reveal behavior are valid.");
JS

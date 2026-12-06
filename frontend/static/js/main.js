const root = document.documentElement;
const header = document.querySelector(".site-header");
const menuToggle = document.querySelector(".nav-toggle");
const navigation = document.querySelector("#primary-navigation");
const navigationLinks = document.querySelectorAll(".nav-links a");
const revealElements = document.querySelectorAll("[data-reveal]");
const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

root.classList.remove("no-js");

const sectionLink = navigation?.querySelector(".nav-section-link");

if (sectionLink) {
    const sectionHash = new URL(sectionLink.href).hash;

    function updateCurrentSection() {
        const isCurrent = window.location.hash === sectionHash
            && document.getElementById(sectionHash.slice(1));

        if (isCurrent) {
            sectionLink.setAttribute("aria-current", "location");
        } else {
            sectionLink.removeAttribute("aria-current");
        }
    }

    updateCurrentSection();
    window.addEventListener("hashchange", updateCurrentSection);
}

function updateScrollState() {
    const isScrolled = window.scrollY > 24;
    root.classList.toggle("is-scrolled", isScrolled);
    if (!header) return;
    header.classList.toggle("is-scrolled", isScrolled);
}

function setMenuState(open) {
    if (!menuToggle || !navigation) return;

    menuToggle.classList.toggle("is-open", open);
    navigation.classList.toggle("is-open", open);
    document.body.classList.toggle("menu-open", open);
    menuToggle.setAttribute("aria-expanded", String(open));
    menuToggle.setAttribute("aria-label", open ? "Close navigation menu" : "Open navigation menu");
}

function closeMenu() {
    setMenuState(false);
}

if (menuToggle && navigation) {
    setMenuState(false);

    menuToggle.addEventListener("click", () => {
        const isOpen = menuToggle.getAttribute("aria-expanded") === "true";
        setMenuState(!isOpen);
    });

    navigationLinks.forEach((link) => {
        link.addEventListener("click", closeMenu);
    });

    document.addEventListener("keydown", (event) => {
        if (event.key !== "Escape" || menuToggle.getAttribute("aria-expanded") !== "true") return;
        closeMenu();
        menuToggle.focus?.();
    });

    window.addEventListener("resize", () => {
        if (window.innerWidth > 768) closeMenu();
    });
}

let scrollFramePending = false;

window.addEventListener("scroll", () => {
    if (scrollFramePending) return;
    scrollFramePending = true;

    window.requestAnimationFrame(() => {
        updateScrollState();
        scrollFramePending = false;
    });
}, { passive: true });

updateScrollState();

document.querySelectorAll(".feature-item").forEach((item) => {
    item.addEventListener("pointermove", (event) => {
        if (event.pointerType !== "mouse" || reducedMotion.matches) return;

        // Use the wrapper's bounds so the image's tilt does not move the reference point.
        const { left, top, width, height } = item.getBoundingClientRect();
        const horizontal = Math.max(-0.5, Math.min(0.5, (event.clientX - left) / width - 0.5));
        const vertical = Math.max(-0.5, Math.min(0.5, (event.clientY - top) / height - 0.5));

        item.style.setProperty("--feature-tilt-x", `${-vertical * 28}deg`);
        item.style.setProperty("--feature-tilt-y", `${horizontal * 28}deg`);
        item.classList.add("is-tilting");
    });

    item.addEventListener("pointerleave", () => {
        item.classList.remove("is-tilting");
        item.style.removeProperty("--feature-tilt-x");
        item.style.removeProperty("--feature-tilt-y");
    });
});

function revealAll() {
    revealElements.forEach((element) => element.classList.add("is-visible"));
}

if (reducedMotion.matches || typeof window.IntersectionObserver !== "function") {
    revealAll();
} else {
    const revealObserver = new window.IntersectionObserver((entries, observer) => {
        entries.forEach((entry) => {
            if (!entry.isIntersecting) return;
            entry.target.classList.add("is-visible");
            observer.unobserve(entry.target);
        });
    }, {
        rootMargin: "0px 0px -8% 0px",
        threshold: 0.12,
    });

    revealElements.forEach((element) => revealObserver.observe(element));
}

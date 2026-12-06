const contactForm = document.querySelector(".contact-form");
const contactFeedback = contactForm?.querySelector("[data-contact-feedback]");
const contactDialog = document.querySelector(".contact-dialog");

if (contactFeedback && contactDialog && typeof contactDialog.showModal === "function") {
    contactDialog.addEventListener("close", () => {
        document.body.classList.remove("contact-dialog-open");
        const field = contactForm.querySelector('[aria-invalid="true"]') || contactForm.querySelector("input");
        field?.focus();
    }, { once: true });

    contactFeedback.removeAttribute("role");
    contactDialog.prepend(contactFeedback);
    contactDialog.showModal();
    document.body.classList.add("contact-dialog-open");
}

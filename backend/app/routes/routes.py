from flask import Blueprint, abort, render_template, request, current_app, flash, redirect, url_for
from jinja2 import TemplateNotFound
from app.validators.contact import validate_contact_form
from app.services.contact_email import build_contact_email, send_contact_email

routes_bp = Blueprint("routes", __name__)

@routes_bp.get("/health")
def health():
    return {"status": "ok"}, 200

@routes_bp.route("/", methods=["GET"])
def home():
    return render_template('index.html'), 200


@routes_bp.route('/contact', methods=["GET", "POST"])
def contact():
    if request.method == "POST":
        fields, error = validate_contact_form(request.form)

        if error:
            return render_template("contact.html", error=error), 400

        contact_email_from = current_app.config["CONTACT_EMAIL_FROM"]
        contact_email_to = current_app.config["CONTACT_EMAIL_TO"]

        email = build_contact_email(
            fields,
            contact_email_from,  # From: Resend's test sender
            contact_email_to,   # To: Resend's simulated inbox
        )

        api_key = current_app.config["RESEND_API_KEY"]

        try:
            send_contact_email(email, api_key)
        except OSError as exc:
            current_app.logger.warning("Contact email failed: %s", type(exc).__name__)
            return render_template(
                "contact.html",
                error="We couldn't confirm that your message was sent. Please try again later.",
                error_title="Delivery unavailable",
            ), 502

        flash("Thanks for reaching out. We'll reply to the email address you provided.", "success")
        return redirect(url_for("routes.contact"), code=303)


    return render_template('contact.html'), 200



@routes_bp.route('/blog', methods=["GET"])
def blog():
    return render_template('blog.html'), 200


@routes_bp.get("/blog/<slug>.html")
def blog_article(slug):
    template_name = f"blog/{slug}.html"
    try:
        return render_template(template_name), 200
    except TemplateNotFound as error:
        if error.name != template_name:
            raise
        abort(404)

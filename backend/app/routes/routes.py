from datetime import date
from secrets import compare_digest, token_urlsafe

from flask import Blueprint, abort, render_template, request, current_app, flash, redirect, session, url_for
from app.services.blog_comments import add_comment, comment_counts, comments_for
from app.validators.contact import validate_contact_form
from app.services.contact_email import build_contact_email, send_contact_email

routes_bp = Blueprint("routes", __name__)

BLOG_POST_DATES = {
    "buying-your-next-phone": date(2026, 12, 4),
    "earbuds-or-headphones": date(2026, 12, 4),
    "choose-a-laptop": date(2026, 12, 4),
    "tablet-note-taking": date(2026, 12, 4),
    "choose-a-game-controller": date(2026, 12, 4),
    "smartwatch-features": date(2026, 12, 4),
}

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
    return render_template("blog.html", post_dates=BLOG_POST_DATES, comment_counts=comment_counts()), 200


@routes_bp.route("/blog/<slug>.html", methods=["GET", "POST"])
def blog_article(slug):
    published_on = BLOG_POST_DATES.get(slug)
    if published_on is None:
        abort(404)

    token = session.get("blog_comment_token")
    if token is None:
        token = token_urlsafe(32)
        session["blog_comment_token"] = token

    name = message = ""
    error = None
    if request.method == "POST":
        request.max_content_length = 16 * 1024
        submitted_token = request.form.get("comment_token", "")
        if not compare_digest(submitted_token.encode(), token.encode()):
            abort(400)

        name = request.form.get("name", "").strip()
        message = request.form.get("message", "").strip()
        if not 1 <= len(name) <= 60 or not 1 <= len(message) <= 1000:
            error = "Enter a name of up to 60 characters and a comment of up to 1,000 characters."
        else:
            add_comment(slug, name, message)
            return redirect(url_for("routes.blog_article", slug=slug, _anchor="comments"), code=303)

    return render_template(
        f"blog/{slug}.html",
        slug=slug,
        published_on=published_on,
        comments=comments_for(slug),
        comment_token=token,
        comment_name=name,
        comment_message=message,
        comment_error=error,
    ), 400 if error else 200

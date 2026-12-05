from flask import Blueprint, abort, render_template, request
from jinja2 import TemplateNotFound
from app.validators.contact import validate_contact_form

routes_bp = Blueprint("routes", __name__)

@routes_bp.route("/", methods=["GET"])
def home():
    return render_template('index.html'), 200


@routes_bp.route('/contact', methods=["GET", "POST"])
def contact():
    if request.method == "POST":
        fields, error = validate_contact_form(request.form)

        if error:
            return render_template("contact.html", error=error), 400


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

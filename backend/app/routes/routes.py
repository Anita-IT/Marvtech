from flask import Blueprint, abort, render_template
from jinja2 import TemplateNotFound


routes_bp = Blueprint("routes", __name__)

@routes_bp.route("/", methods=["GET"])
def home():
    return render_template('index.html')


@routes_bp.route('/contact', methods=["GET"])
def contact():
    return render_template('contact.html')



@routes_bp.route('/blog', methods=["GET"])
def blog():
    return render_template('blog.html')


@routes_bp.get("/blog/<slug>.html")
def blog_article(slug):
    template_name = f"blog/{slug}.html"
    try:
        return render_template(template_name)
    except TemplateNotFound as error:
        if error.name != template_name:
            raise
        abort(404)

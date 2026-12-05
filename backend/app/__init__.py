from flask import Flask
from pathlib import Path


def create_app():
    project_root = Path(__file__).resolve().parents[2]
    frontend_dir = project_root / "frontend"


    app = Flask(
        __name__, 
        template_folder=frontend_dir / "templates" , 
        static_folder=frontend_dir / "static"
    )


    from app.routes.routes import routes_bp

    app.register_blueprint(
        routes_bp
    )

    return app
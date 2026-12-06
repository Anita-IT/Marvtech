from flask import Flask
from pathlib import Path
from app.config import Config


def create_app():

    project_root = Path(__file__).resolve().parents[2]
    frontend_dir = project_root / "frontend"


    app = Flask(
        __name__, 
        template_folder=frontend_dir / "templates" , 
        static_folder=frontend_dir / "static"
    )

    # Load application configuration
    app.config.from_object(Config)

    # Validate required configuration
    if not app.config["SECRET_KEY"]:
        raise RuntimeError("SECRET_KEY must be configured")

    if not app.config.get("RESEND_API_KEY"):
        raise RuntimeError("RESEND_API_KEY must be configured")
    

    from app.routes.routes import routes_bp

    app.register_blueprint(
        routes_bp
    )

    return app
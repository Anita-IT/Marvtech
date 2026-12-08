import sqlite3
from contextlib import contextmanager
from pathlib import Path

from flask import current_app


@contextmanager
def comment_database():
    configured_path = current_app.config.get("BLOG_COMMENTS_DB")
    path = Path(configured_path) if configured_path else Path(current_app.instance_path) / "blog-comments.sqlite3"
    path.parent.mkdir(parents=True, exist_ok=True)

    connection = sqlite3.connect(path)
    connection.row_factory = sqlite3.Row
    try:
        with connection:
            connection.execute("""
                CREATE TABLE IF NOT EXISTS blog_comments (
                    id INTEGER PRIMARY KEY,
                    slug TEXT NOT NULL,
                    name TEXT NOT NULL,
                    message TEXT NOT NULL,
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            yield connection
    finally:
        connection.close()


def comment_counts():
    with comment_database() as connection:
        return dict(connection.execute("SELECT slug, COUNT(*) FROM blog_comments GROUP BY slug"))


def comments_for(slug):
    with comment_database() as connection:
        return connection.execute(
            "SELECT name, message, created_at FROM blog_comments WHERE slug = ? ORDER BY id DESC",
            (slug,),
        ).fetchall()


def add_comment(slug, name, message):
    with comment_database() as connection:
        connection.execute(
            "INSERT INTO blog_comments (slug, name, message) VALUES (?, ?, ?)",
            (slug, name, message),
        )

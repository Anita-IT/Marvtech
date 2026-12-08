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
            connection.execute("""
                CREATE TABLE IF NOT EXISTS blog_likes (
                    slug TEXT NOT NULL,
                    reader_id TEXT NOT NULL,
                    PRIMARY KEY (slug, reader_id)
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


def post_likes(reader_id):
    with comment_database() as connection:
        counts = dict(connection.execute("SELECT slug, COUNT(*) FROM blog_likes GROUP BY slug"))
        liked_posts = {
            row["slug"] for row in connection.execute(
                "SELECT slug FROM blog_likes WHERE reader_id = ?", (reader_id,)
            )
        }
        return counts, liked_posts


def set_post_like(slug, reader_id, liked):
    with comment_database() as connection:
        if liked:
            connection.execute("INSERT OR IGNORE INTO blog_likes (slug, reader_id) VALUES (?, ?)", (slug, reader_id))
        else:
            connection.execute("DELETE FROM blog_likes WHERE slug = ? AND reader_id = ?", (slug, reader_id))

        return connection.execute("SELECT COUNT(*) FROM blog_likes WHERE slug = ?", (slug,)).fetchone()[0]

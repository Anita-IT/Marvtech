# Marvtech

Marvtech is a business website for a gadget store. It introduces the business, publishes gadget buying guides, and lets visitors send inquiries through a contact form. Flask renders the pages with Jinja, and the frontend uses HTML, CSS, and vanilla JavaScript.

## Run locally

Use Python 3.13 or 3.14. The smoke test also requires Bash and Node.js.

From the repository root, create a virtual environment and install the backend dependencies.

```bash
python3 -m venv backend/.venv
source backend/.venv/bin/activate
python -m pip install -r backend/requirements.txt
```

Create `backend/.env` with these settings. Generate a value for `SECRET_KEY` with `python -c "import secrets; print(secrets.token_hex(32))"`.

```dotenv
SECRET_KEY=replace_with_a_generated_secret
RESEND_API_KEY=replace_with_your_resend_api_key
CONTACT_EMAIL_FROM=onboarding@resend.dev
CONTACT_EMAIL_TO=delivered@resend.dev
```

The example addresses simulate email delivery in Resend. Use a real Resend sending key to test the contact form. For production, set `CONTACT_EMAIL_FROM` to an address on your verified sending domain and `CONTACT_EMAIL_TO` to the inbox you monitor. The visitor’s email is used as `Reply-To`.

Start Flask with `python backend/run.py`, then open `http://localhost:3000`. Restart Flask after changing the environment settings. Git ignores `.env` files.

## Routes

| URL | Purpose |
| --- | --- |
| `/` | Business homepage and featured gadgets |
| `/blog` | Gadget buying guides |
| `/blog/<slug>.html` | An individual article |
| `/contact` | Contact form and submission handler |
| `/health` | Health check that returns `{"status": "ok"}` |

## Run the smoke test

```bash
bash frontend/tests/site-smoke.sh
```

The test checks rendered pages, internal links, and navigation and reveal behavior. It runs without launching a web server or sending emails. It uses `backend/.venv/bin/python` when that environment exists.

## Docker and Coolify

Build the image from the repository root and pass the environment file when starting the container.

```bash
docker build -t marvtech .
docker run --rm --env-file backend/.env -p 5000:5000 marvtech
```

Gunicorn serves the container on port `5000`. In Coolify, use the repository’s `Dockerfile`, configure the four environment variables above, and use `/health` as the HTTP health check path. The Docker build excludes `.env` files.

## Project layout

```text
backend/
  app/           Flask app factory, config, routes, validation, and email service
  run.py         Local entry point and Gunicorn app module
frontend/
  templates/     Jinja layouts and pages
  static/        CSS, JavaScript, and images
  tests/         Site smoke test
Dockerfile       Container build and Gunicorn startup command
```

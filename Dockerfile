
FROM python:3.13-slim

WORKDIR /app

COPY backend/requirements.txt ./backend/requirements.txt

RUN pip install --no-cache-dir -r backend/requirements.txt \
    && pip install --no-cache-dir gunicorn

COPY backend/app ./backend/app
COPY backend/run.py ./backend/run.py
COPY frontend ./frontend

RUN useradd --create-home appuser \
    && install -d -o appuser -g appuser /app/backend/instance
USER appuser

WORKDIR /app/backend
VOLUME ["/app/backend/instance"]

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--threads", "2", "--access-logfile", "-", "run:app"]

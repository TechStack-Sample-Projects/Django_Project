FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    netcat-openbsd \
    curl \
 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /app/
RUN pip install --upgrade pip \
 && pip install -r requirements.txt

COPY ./app /app

COPY wait-for-db.sh /app/wait-for-db.sh
RUN chmod +x /app/wait-for-db.sh

RUN python manage.py collectstatic --noinput

EXPOSE 8000

CMD ["/app/wait-for-db.sh", "db", "gunicorn", "app.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3", "--log-level", "info"]

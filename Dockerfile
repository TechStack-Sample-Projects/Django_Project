# Use Python slim image as base
FROM python:3.11-slim-bullseye

# Set working directory
WORKDIR /app

# Copy dependency list first to leverage caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy project files
COPY . .

# Move into Django app directory
WORKDIR /app/app

# Collect static files (for WhiteNoise + Nginx)
RUN python manage.py collectstatic --noinput

# Expose Gunicorn port
EXPOSE 8000

# Start Gunicorn server
CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3", "--log-level", "info"]

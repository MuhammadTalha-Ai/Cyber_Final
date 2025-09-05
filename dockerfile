# Dockerfile
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# System deps (build tools for some Python wheels)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
 && rm -rf /var/lib/apt/lists/*

# Copy and install Python deps
COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

# Ensure prod server & static serving
RUN pip install gunicorn whitenoise

# Copy project
COPY . .

# Collect static (uses STATIC_ROOT)
RUN python manage.py collectstatic --noinput

# App runs on 8000 in the container
EXPOSE 8000
ENV PORT=8000

# Start Gunicorn
# TIP: WEB_CONCURRENCY can be set in App Settings if needed
CMD gunicorn fyp.wsgi:application --bind 0.0.0.0:${PORT} --workers ${WEB_CONCURRENCY:-3} --timeout 120

FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Run as an unprivileged user; it only needs to write migrations and collected static files.
RUN useradd --system app && mkdir -p /app/staticfiles && chown app /app/staticfiles /app/content/migrations
USER app

EXPOSE 8000
ENTRYPOINT ["sh", "/app/entrypoint.sh"]
CMD ["gunicorn", "BarisEditorial.wsgi:application", "--bind", "0.0.0.0:8000"]

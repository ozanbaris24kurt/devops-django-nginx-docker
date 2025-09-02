FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV DJANGO_SETTINGS_MODULE=BarisEditorial.settings

EXPOSE 8000
CMD ["gunicorn", "BarisEditorial.wsgi:application", "-b", "0.0.0.0:8000"]

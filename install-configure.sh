#!/usr/bin/env bash
set -euo pipefail

if [ ! -f .env ]; then
  cp env_sample .env
  echo "Created .env from env_sample"
fi

if [ "${1-}" = "local" ]; then
  python3 -m venv .venv
  source .venv/bin/activate
  pip install -r requirements.txt
  python manage.py migrate
  echo "from django.contrib.auth import get_user_model; U=get_user_model(); u=U.objects.filter(username='${ADMIN_USER:-admin}').first(); U.objects.create_superuser('${ADMIN_USER:-admin}', '${ADMIN_EMAIL:-admin@example.com}', '${ADMIN_PASSWORD:-<change-me>}') if not u else None"   | python manage.py shell
  python manage.py runserver
  exit 0
fi

docker compose up --build

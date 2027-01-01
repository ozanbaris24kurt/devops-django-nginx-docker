#!/bin/sh
set -e

python manage.py makemigrations content --noinput
python manage.py migrate --noinput
python manage.py collectstatic --noinput

# Create the admin account on first start only.
python manage.py shell -c '
import os
from django.contrib.auth import get_user_model

User = get_user_model()
username = os.environ["ADMIN_USER"]
if not User.objects.filter(username=username).exists():
    User.objects.create_superuser(username, os.environ["ADMIN_EMAIL"], os.environ["ADMIN_PASSWORD"])
    print("Created admin user:", username)
'

exec "$@"

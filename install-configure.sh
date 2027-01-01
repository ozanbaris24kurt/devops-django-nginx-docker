#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example. Fill in the <...> values, then run this script again."
  exit 1
fi

if grep -Eq '^[A-Z_]+=<' .env; then
  echo ".env still contains <...> placeholders." >&2
  exit 1
fi

if [ ! -f ssl/cert.pem ] || [ ! -f ssl/key.pem ]; then
  MSYS_NO_PATHCONV=1 openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
    -keyout ssl/key.pem -out ssl/cert.pem \
    -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
fi

docker compose up --build

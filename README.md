# Django + Gunicorn + Nginx with Docker Compose

A small Django blog ("Barış Editorial") deployed as a three-container stack: Nginx terminates HTTPS and proxies to Gunicorn, which runs Django against PostgreSQL.

I built it during my DevOps internship at Boyner (July–September 2025). The focus is the deployment setup; the application itself is deliberately simple: posts with tags, a search box and the Django admin. The UI is in Turkish.

## Architecture

```mermaid
flowchart LR
    client([Browser])
    subgraph compose [Docker Compose network]
        nginx["Nginx<br/>reverse proxy, TLS"]
        web["Gunicorn + Django<br/>:8000"]
        db[("PostgreSQL<br/>:5432")]
        static[/static_files volume/]
    end
    client -- "HTTP :80 (301 to HTTPS)" --> nginx
    client -- "HTTPS :443" --> nginx
    nginx -- proxy_pass --> web
    web --> db
    web -- collectstatic --> static
    static -- "/static/" --> nginx
```

| Service | Image | Role |
|---|---|---|
| `nginx` | `nginx:alpine` | The only service with published ports. Redirects HTTP to HTTPS, terminates TLS, serves static files. |
| `web` | built from `Dockerfile` (Python 3.12) | Generates and applies migrations, collects static files, creates the admin user, then starts Gunicorn as a non-root user. |
| `db` | `postgres:17-alpine` | Data is kept in the `postgres_data` volume. `web` waits for its health check. |

## Getting started

Requirements: Docker with Docker Compose v2, and OpenSSL. On Windows, run the commands in Git Bash.

**1. Clone**

```bash
git clone https://github.com/ozanbaris24kurt/devops-django-nginx-docker.git
cd devops-django-nginx-docker
```

**2. Configure**

```bash
cp .env.example .env
```

Replace every `<...>` value in `.env`. There are no default passwords: Compose refuses to start if a required value is missing. A random string for `SECRET_KEY` or a password can be generated with `openssl rand -hex 32`.

**3. Create a self-signed certificate**

Certificates and keys are not stored in the repository.

```bash
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout ssl/key.pem -out ssl/cert.pem \
  -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
```

In Git Bash, prefix the command with `MSYS_NO_PATHCONV=1` so that `/CN=localhost` is not rewritten as a file path.

**4. Run**

```bash
docker compose up --build
```

Open <https://localhost> and accept the browser warning (expected for a self-signed certificate). The admin panel is at <https://localhost/admin/>; sign in with `ADMIN_USER` and `ADMIN_PASSWORD`.

`./install-configure.sh` wraps steps 2–4.

**Stop**

```bash
docker compose down      # keeps the database
docker compose down -v   # also deletes the database
```

## What I learned

- **Reverse proxy and application server:** why Nginx sits in front of Gunicorn, and which headers (`Host`, `X-Forwarded-For`, `X-Forwarded-Proto`) Django needs to know about the original request.
- **TLS termination:** creating a certificate with OpenSSL, redirecting HTTP to HTTPS, and telling Django it is behind a proxy so that CSRF checks and secure cookies work.
- **Static files:** Gunicorn does not serve them, so `collectstatic` writes to a shared volume that Nginx reads.
- **Service orchestration:** startup order with health checks, named volumes, and publishing only the proxy's ports.
- **Secrets:** keeping passwords and private keys out of Git and passing configuration through environment variables.

## Credits and license

This project is based on [PyEditorial](https://github.com/mavenium/PyEditorial), an open source Django CMS by [mavenium](https://github.com/mavenium). While building it I used the examples in [Ege Tunç Kanat's fork](https://github.com/egetunckanat/PyEditorial). The application here is a much smaller version with its own Docker setup.

Licensed under the [GNU General Public License v3.0](LICENSE).

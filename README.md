# pet-project

URL shortener API on Rails 8.

## Stack

- Ruby 4.0 / Rails 8.1 (api-only)
- PostgreSQL 16
- Redis 7
- Sidekiq 7
- Devise + devise-jwt
- RSpec
- Docker / docker-compose
- GitHub Actions

## Run

```bash
docker compose up
```

App on http://localhost:3000.

## Endpoints

- `POST /api/v1/auth/register` — register
- `POST /api/v1/auth/login` — login (JWT in `Authorization` header)
- `DELETE /api/v1/auth/logout` — revoke JWT
- `POST /api/v1/links` — create link (anon or with JWT)
- `GET /api/v1/links` — list own links (JWT)
- `GET /api/v1/links/:id` — show (JWT)
- `PATCH /api/v1/links/:id` — update (JWT)
- `DELETE /api/v1/links/:id` — delete (JWT)
- `GET /api/v1/links/:id/stats` — clicks stats (JWT)
- `GET /:code` — redirect to original URL

## Test

```bash
bundle exec rspec
```

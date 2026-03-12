---
title: Railway
summary: Deploy Paperclip to Railway with Postgres, a persistent volume, and public auth
---

Use this when you want a Railway-native Paperclip deployment with:

- authenticated public access
- a managed Railway Postgres service
- a persistent volume for Paperclip home, uploads, secrets, and local workspace state

## Recommended Railway shape

Create one Railway project with:

1. An app service built from the Paperclip repo
2. A Railway Postgres service
3. A persistent volume mounted to `/paperclip`
4. A generated Railway domain for the app service

Paperclip should run in:

- `PAPERCLIP_DEPLOYMENT_MODE=authenticated`
- `PAPERCLIP_DEPLOYMENT_EXPOSURE=public`

## Required app variables

Set these on the Paperclip app service:

```txt
HOST=0.0.0.0
SERVE_UI=true
PAPERCLIP_HOME=/paperclip
PAPERCLIP_DEPLOYMENT_MODE=authenticated
PAPERCLIP_DEPLOYMENT_EXPOSURE=public
PAPERCLIP_PUBLIC_URL=https://${{RAILWAY_PUBLIC_DOMAIN}}
BETTER_AUTH_SECRET=${{secret:64}}
DATABASE_URL=${{Postgres.DATABASE_URL}}
```

Notes:

- `PAPERCLIP_PUBLIC_URL` gives authenticated public deployments an explicit canonical URL.
- `BETTER_AUTH_SECRET` is required in authenticated mode.
- `DATABASE_URL` points Paperclip at the Railway Postgres service instead of embedded Postgres.
- The `/paperclip` volume still matters even with external Postgres because Paperclip stores local encrypted secrets, uploaded assets, backups, and runtime workspace state there.

## Healthcheck

Paperclip exposes:

```txt
/api/health
```

The repo includes a root `railway.toml` that configures Railway to use this path as the deployment healthcheck.

## Template guidance

When turning the configured Railway project into a template:

1. Generate a public domain for the Paperclip service before creating the template.
2. Use reference variables where possible.
3. Keep `BETTER_AUTH_SECRET` as a template function instead of a fixed literal.
4. Include the Postgres service and the `/paperclip` volume in the template.

Recommended template service variables:

```txt
HOST=0.0.0.0
SERVE_UI=true
PAPERCLIP_HOME=${{RAILWAY_VOLUME_MOUNT_PATH}}
PAPERCLIP_DEPLOYMENT_MODE=authenticated
PAPERCLIP_DEPLOYMENT_EXPOSURE=public
PAPERCLIP_PUBLIC_URL=https://${{RAILWAY_PUBLIC_DOMAIN}}
BETTER_AUTH_SECRET=${{secret:64}}
DATABASE_URL=${{Postgres.DATABASE_URL}}
```

## Tradeoff

If you want the absolute simplest single-service setup, you can omit `DATABASE_URL` and rely on embedded PostgreSQL with the `/paperclip` volume. That is fine for demos and personal installs, but the Postgres-backed shape above is the better default for a public Railway template.

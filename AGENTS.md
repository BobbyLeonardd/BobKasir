# BobKasir v0.4 - Workspace Guide

Offline-first multi-device Android POS (Flutter + local SQLite) paired with an Express.js + Prisma + PostgreSQL backend by BobbyCompany.

## Hard Rules

- **No Docker**: never create `Dockerfile` or `docker-compose.yml`. Run Node, PostgreSQL, and Flutter natively.
- **Indonesian Timezones**: support all 3 Indonesian IANA zones (`Asia/Jakarta` WIB default, `Asia/Makassar` WITA, `Asia/Jayapura` WIT) via `backend/src/lib/timezone.js`.
- **Git**: local commits on `master` unless the user explicitly asks to push to a remote.
- **Clean text**: avoid UTF-8 em dashes (`\u2014`) in code, docs, and templates.

## Repository Layout

| Path | Purpose |
|---|---|
| `PRD_BobKasir.md` | Authoritative product specification (v0.4) |
| `mockup-tema-bobkasir.html` | Visual UI reference (Tema 3: Terakota Hangat, light & dark) |
| `docs/superpowers/specs/` | Architecture spec (`2026-11-14-bobkasir-backend-design.md`) |
| `docs/superpowers/plans/` | Implementation plan (`2026-11-14-bobkasir-backend.md`) |
| `backend/` | Express (`^4.22.3`) + Prisma (`^6.19.3`) REST API, Socket.IO, scheduler, public web pages |

## Backend Commands (`cd backend`)

```powershell
# Schema validation & Prisma client generation (no live DB required for check)
$env:DATABASE_URL="postgresql://postgres:postgres@localhost:5432/bobkasir"
npm run prisma:validate
npm run prisma:generate

# Offline API & unit tests (uses inMemoryPrisma + mock adapters)
npm test

# Run server (requires backend/.env copied from backend/.env.example + live PostgreSQL)
npm run dev
npm start
```

## Current Status & Next Step

- **Done (2026-11-14)**: Backend v0.4 MVP, senior code review fixes, 3 Indonesian timezones, and public pages (`/privacy`, `/terms`, `/delete-account`) verified (`24/24` offline tests).
- **Pending live infra**: `backend/.env` is not created yet; `backend/prisma/migrations/` is not generated yet (`npm run prisma:migrate` needs PostgreSQL); DOKU SNAP QRIS MPM, SMTP/Brevo, Google OAuth, FCM, and S3/R2 still need real credentials for live integration testing.
- **Next**: Build the Flutter Android frontend per `PRD_BobKasir.md` (local Flutter SDK observed at `C:\flutter\flutter_windows_3.41.6-stable\flutter\bin\flutter.bat`; run `flutter doctor` before scaffolding).

For historical notes and full project memory, see `C:\Users\Bobby Leonardo\.claude\projects\C--project-BobKasir\memory\MEMORY.md`.

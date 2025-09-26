# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

Project summary
- Full‑stack TypeScript app for AI‑assisted travel planning and booking.
- Frontend: React + Vite (client is the Vite root).
- Backend: Express server with Passport auth (local + Google OAuth), Stripe payments, Socket.IO, and a Postgres (Neon) database via Drizzle ORM, with automatic in‑memory fallback when DB is unavailable.
- Shared: Type definitions and schema used by both client and server.

Quick commands (PowerShell)
- Install dependencies (lockfile present):
```powershell path=null start=null
npm ci
```
- Or install normally:
```powershell path=null start=null
npm install
```
- Create local env file from example:
```powershell path=null start=null
Copy-Item .env.example .env -Force
```
- Start development (Express + Vite middleware):
```powershell path=null start=null
npm run dev
```
- Type check:
```powershell path=null start=null
npm run check
```
- Build (client with Vite, server bundled with esbuild):
```powershell path=null start=null
npm run build
```
- Run production build:
```powershell path=null start=null
npm start
```
- Push database schema with Drizzle (requires DATABASE_URL in .env):
```powershell path=null start=null
npm run db:push
```
- Health checks (once server is running):
  - API: GET http://localhost:5000/api/health
  - Simple: GET http://localhost:5000/status

Notes on tests
- There is no configured test runner (no Jest/Vitest present). Running a single test is not applicable until a test framework is added.

Environment configuration
- Copy .env.example to .env and fill required values. Minimum for local work:
  - DATABASE_URL (Postgres, used by Drizzle/Neon)
  - SESSION_SECRET
  - OPENAI_API_KEY (AI features)
  - STRIPE_SECRET_KEY (payments)
  - GOOGLE_MAPS_API_KEY (maps)
  - Optional: GETOTP_API_KEY (OTP), RAPID_API_KEY, AMADEUS_API_KEY, etc.
- PORT defaults to 5000 for dev in server/index.ts; Vite runs via middleware during development.
- Storage auto‑selects:
  - If Postgres connection works → PostgresStorage with connect‑pg‑simple session store
  - Else → InMemoryStorage with memorystore

High‑level architecture
- Client (Vite React SPA)
  - Vite config sets client as project root and outputs to dist/public. Aliases:
    - @ → client/src
    - @shared → shared
  - App boot: client/src/main.tsx mounts App inside ThemeProvider and ErrorBoundary and initializes PWA (client/src/pwa.ts).
  - Routing: Wouter (client/src/App.tsx). Most pages are lazy‑loaded to improve first paint; protected routes via ProtectedRoute and AuthProvider. React Query (TanStack) is used for data fetching and caching.
- Server (Express)
  - Entry: server/index.ts initializes Express, CORS, compression, session/auth, registers routes, and conditionally integrates Vite dev middleware (setupVite) in development. In production it serves static assets from dist/public via serveStatic.
  - Auth: server/auth.ts
    - Sessions with express-session. Local strategy (username/password) via scrypt hashing; Google OAuth via passport-google-oauth20 (optional, controlled by env). Exposes /api/login, /api/logout, /api/user and Google OAuth routes (/auth/google, callback).
  - Routes: server/routes.ts
    - Mounts domain routes under /api/* (subscriptions, flights, stock-images, quick-planner, AI assistants, payments, OTP, diagnostics, etc.). Provides health and diagnostics endpoints and minimal HTML status pages for domain troubleshooting.
  - WebSockets: server/websocket.ts sets up Socket.IO for real‑time features (chat/location), initialized from server/index.ts.
  - Vite integration: server/vite.ts defines setupVite (dev) and serveStatic (prod SPA fallback), using dist/public/index.html in production.
- Shared contracts (shared)
  - shared/schema.ts defines Drizzle table schemas, Zod insert/validation schemas, and shared domain types (users, airports, bookings, expenses, etc.). Imported by both server and client via @shared alias.

Build and runtime flow
1) Development
   - npm run dev starts Express on 0.0.0.0:5000 and attaches Vite middleware (HMR). SPA is served by Vite; API under /api/*.
2) Production build
   - npm run build:
     - Vite builds the client into dist/public
     - esbuild bundles server/index.ts to dist/server
     - Copies server/services, shared, and public into dist
   - npm start runs node dist/server/index.js; Express serves static files from dist/public and the API from the bundled server.

Conventions and important details
- CORS: server/index.ts allows localhost and Replit domains; credentials enabled.
- CSP: server/routes.ts sets a comprehensive CSP header aligned to external providers used (Stripe, Google APIs, OpenStreetMap, OpenAI/Anthropic, RapidAPI, etc.).
- Diagnostic endpoints helpful during development/deployments: /api/deployment-diagnostics, /aitravelglobe-status, /minimal-check.
- Aliases in Vite (and tsconfig paths) ensure cross‑package imports without deep relative paths.

What to read first (for new contributors/agents)
- package.json scripts: build/dev/start/check/db:push
- vite.config.ts: client root, output dir, aliases
- server/index.ts: app bootstrap, dev/prod branching, Vite/SPA serving, WebSocket initialization
- server/routes.ts: main API surface and integrations
- server/auth.ts: session/strategies and auth routes
- shared/schema.ts: DB schema and shared types
- README.md: stack overview, features, and project structure
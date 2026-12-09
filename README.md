# VoltBook — Advanced Laptop E-Commerce Monorepo

> **Co-Architected & Co-Engineered by Gemini + DeepSeek**
> Production-grade Laptop E-Commerce platform featuring a React/Vite/Tailwind/TypeScript Web Storefront, Node.js/Express/Prisma/TypeScript REST API, and Flutter Mobile App in a unified `pnpm` + Turborepo monorepo.

## Architecture Overview

| Layer | Stack | Highlights |
|---|---|---|
| **Web Storefront** (`apps/web`) | React 18, Vite, TypeScript, Tailwind CSS, Zustand | Smart Hardware Filters, Side-by-Side Spec Comparator (up to 4), Interactive Variant Configurator, AI Laptop Advisor, Cart + Promo Codes, Order Tracking FSM, Admin Dashboard, Dark/Light Pro UI |
| **Backend API** (`apps/api`) | Node.js, Express, TypeScript, Prisma (SQLite/PostgreSQL), Zod, JWT, Helmet | OWASP security headers, rate limiting, strict Zod DTO validation, atomic checkout stock transactions, RBAC admin endpoints, deterministic AI Recommender scoring engine |
| **Mobile App** (`apps/mobile`) | Flutter 3, Riverpod, Dio | Shared design tokens, offline-resilient catalog, hardware filters, spec comparator, AI Laptop Advisor, cart & order tracking |
| **Shared Packages** (`packages/*`) | TypeScript + Zod (`@voltbook/types`), Design Tokens (`ui-tokens`) | Single source of truth for API contracts and cross-platform theme tokens |
| **CI/CD & Infra** (`infra/`) | GitHub Actions templates (`infra/ci/`) + Docker Compose | Automated Web CI, API typecheck + unit tests, Flutter Android Release APK build (`voltbook-apk`) |

## Gemini + DeepSeek Co-Engineering Log

1. **DeepSeek** designed the monorepo folder topology, Prisma relational schema, REST endpoint map, and authored the deterministic, zero-dependency AI Laptop Recommender (`apps/api/src/modules/recommender/recommender.service.ts`) + controller + test contract.
2. **Gemini** reviewed and hardened the architecture:
   - Patched schema gaps (`storageGb`, `color` on `Variant`, `rating` on `Review`, JSON-encoded `images` for seamless SQLite/PostgreSQL portability).
   - Fixed a weight-normalization bug in `normalizeWeights()` where `portability` and `battery` were divided by `10` instead of `total`, ensuring all 8 scoring axes sum strictly to `1.0`.
   - Extended hardware benchmark tables for 2026 silicon (RTX 50-series, Core Ultra 200, Ryzen AI 9, Apple M4).
   - Implemented the full Web Storefront, Backend REST modules, Flutter Mobile App, Docker Compose stack, and CI/CD workflow templates.

## Quick Start

### 1. Install Dependencies
```bash
pnpm install
```

### 2. Run Backend API
```bash
cd apps/api
cp .env.example .env
pnpm prisma:push
pnpm prisma:seed
pnpm dev
```

### 3. Run Web Storefront
```bash
cd apps/web
pnpm dev
```
*(Works immediately with built-in catalog fallback even before starting the API, and switches automatically to live API when `VITE_API_URL` is configured.)*

### 4. Run Flutter Mobile App
```bash
cd apps/mobile
flutter pub get
flutter run
```

### 5. Enable GitHub Actions CI/CD (Web + API + Android Release APK)
Move the workflow templates from `infra/ci/` into `.github/workflows/`:
```bash
mkdir -p .github/workflows && cp infra/ci/*.yml .github/workflows/
git add .github/workflows && git commit -m "ci: enable GitHub Actions workflows" && git push
```

## Demo Promo Codes
- `VOLT10` — 10% off orders above `$500`
- `PRO200` — `$200` flat discount on orders above `$1,500`

## 10x / 100x Scale Path
- **Database**: Swap `DATABASE_URL` from SQLite to managed PostgreSQL (Supabase / RDS) with read replicas and composite indexes on `(brand, category, price)` and `(ramGb, storageGb, gpu)`.
- **Caching & Search**: Add Redis cache-aside for `GET /api/laptops` faceted queries and Meilisearch/Typesense for sub-10ms typo-tolerant hardware search.
- **Payments & Media**: Plug Stripe Checkout webhooks into `PATCH /api/orders/:id/status` and serve laptop imagery via Cloudflare R2 + CDN.

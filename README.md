# Google Review Platform

SaaS untuk mengelola perangkat QR Code & NFC yang mengarahkan pelanggan ke halaman Google Review sebuah bisnis.

Fokus fase saat ini: **Authentication & Business Verification**. Lihat dokumentasi sebelum menulis kode.

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`AGENTS.md`](./AGENTS.md) | Aturan kerja AI agent, scope, security rules |
| [`docs/PRD_AUTH.md`](./docs/PRD_AUTH.md) | Requirement produk autentikasi & verifikasi |
| [`docs/TASKS_AUTH.md`](./docs/TASKS_AUTH.md) | Task per fase + acceptance criteria |

## Stack

- Next.js 16.5 (App Router, Turbopack) + React 19
- TypeScript (strict)
- Tailwind CSS 4 + shadcn/ui
- Supabase Auth, PostgreSQL, RLS
- Zod
- Resend (email)
- Vitest + Playwright

## Menjalankan

```bash
npm install
cp .env.example .env.local   # isi kredensial Supabase & Resend
npm run dev
```

Buka http://localhost:3000.

Untuk Supabase lokal (butuh Docker):

```bash
npx supabase start
npx supabase db reset   # setelah migration tersedia
```

## Script

| Perintah | Fungsi |
|---|---|
| `npm run dev` | Development server |
| `npm run build` | Production build |
| `npm run lint` | ESLint |
| `npm run typecheck` | Generate route types + `tsc --noEmit` |
| `npm test` | Unit/integration test (Vitest) |
| `npm run test:watch` | Vitest watch |
| `npm run test:e2e` | E2E test (Playwright) |

## Struktur

```
src/app/            # routes (App Router)
src/components/ui/  # komponen shadcn/ui
src/lib/            # utilitas & client
src/test/           # setup Vitest
e2e/                # test Playwright
supabase/           # config & migration
```

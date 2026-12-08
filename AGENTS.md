# AGENTS.md — Aturan Kerja AI Coding Agent

> **Dokumen ini adalah kontrak kerja untuk AI Coding Agent.**
> Baca seluruh dokumen ini sebelum menyentuh file apa pun.
> Dokumen ini hanya mengatur **sistem Authentication & Business Verification**. Bukan dashboard, bukan QR/NFC, bukan billing.

| Item | Nilai |
|---|---|
| Versi dokumen | 1.0 |
| Tanggal | 2026-12-08 |
| Status | Draft — menunggu persetujuan manusia |
| Dokumen pasangan | `docs/PRD_AUTH.md`, `docs/TASKS_AUTH.md` |
| Cakupan | Authentication, Registration, Invitation, Business Verification, Authorization |

**Urutan otoritas dokumen (jika terjadi konflik):**

1. Instruksi langsung manusia (Product Owner) pada sesi berjalan.
2. `docs/PRD_AUTH.md` — sumber kebenaran requirement produk.
3. `docs/TASKS_AUTH.md` — urutan eksekusi dan acceptance criteria per task.
4. `AGENTS.md` (dokumen ini) — aturan operasional.
5. Konvensi yang sudah ada di repository.

Jika ada konflik yang tidak bisa diselesaikan dengan urutan di atas: **berhenti dan bertanya**. Jangan memilih sendiri.

---

## 1. Status Repository (Hasil Inspeksi & Scaffold)

Inspeksi awal **2026-12-08**: direktori kosong. Scaffold Phase 0 sudah dijalankan pada tanggal yang sama.

| Yang diperiksa | Hasil |
|---|---|
| Package manager | **npm 11.20.0**, lockfile `package-lock.json` |
| Node | **v26.13.0** |
| Next.js | **16.5.1** (App Router, Turbopack, Cache Components) |
| React / React DOM | **19.3.1** |
| TypeScript | **5.x**, `strict: true` |
| Styling | **Tailwind CSS 4.3.3** (`@tailwindcss/turbopack`) |
| Komponen UI | **shadcn/ui** style `base-nova` (`@base-ui/react`), `components.json` |
| Validasi | **Zod 4** |
| Auth & DB | `@supabase/supabase-js`, `@supabase/ssr` |
| Email | **Resend** SDK |
| Testing | **Vitest 5** + Testing Library; **Playwright 1.65** (chromium terpasang) |
| Supabase CLI | **3.5.0**, `supabase/config.jsonc` ada; **belum ada migration** |
| Linter | ESLint 10 (`eslint.config.mjs`) |
| Env | `.env.example` ada; `.env.local` belum dibuat |
| Git | **Belum** diinisialisasi |

**Struktur aktual:**

```
AGENTS.md
docs/{PRD_AUTH.md,TASKS_AUTH.md}
e2e/home.spec.ts
public/
src/
  app/{layout.tsx,page.tsx,globals.css}
  components/ui/            # shadcn: button, input, label, checkbox, card,
                            # alert, tabs, dropdown-menu, sonner, separator
  lib/utils.ts
  test/setup.ts
supabase/config.jsonc
.env.example
components.json
next.config.ts
vitest.config.mts
playwright.config.ts
```

**Aturan yang tetap berlaku:**

- Jangan mengarang file/folder di luar struktur di atas. Jika butuh folder baru, jelaskan alasannya di task.
- Jangan mengganti versi/library tanpa persetujuan; versi aktual ada di `package.json` + lockfile.
- `next dev` menambahkan blok aturan Next.js di akhir `AGENTS.md` secara otomatis — biarkan, jangan hapus manual.
- **Belum ada migration Supabase.** Phase 1 dimulai dari pembuatan schema.

---

## 2. Project Overview

Platform SaaS untuk mengelola perangkat **QR Code** dan **NFC** yang mengarahkan pelanggan langsung ke **halaman Google Review** milik sebuah toko.

- Tidak ada Customer Page. Scan QR / tap NFC → redirect langsung ke Google Review toko.
- Dua jenis pengguna: **Super Admin** (pengelola platform) dan **Business** (pemilik toko).
- Model bisnis: Business mendaftar, diverifikasi manual oleh Super Admin, lalu mendapat akses.

**Yang sedang dibangun pada fase ini: hanya fondasi Authentication + Business Verification.**

---

## 3. Scope Lock

### 3.1 In Scope

- Login email + password (Supabase Auth).
- Registrasi Business (self registration).
- Registrasi Business via undangan Super Admin.
- Verifikasi email.
- Lupa password & reset password.
- Remember me / pengelolaan sesi.
- Role-based access control (2 role).
- Verifikasi bisnis manual oleh Super Admin (approve / reject / suspend).
- Proteksi route berdasarkan autentikasi, role, dan status verifikasi.
- Audit log untuk aktivitas auth & verifikasi.

### 3.2 Out of Scope — **DILARANG DIIMPLEMENTASIKAN**

- Super Admin Dashboard secara keseluruhan.
- Business Dashboard secara keseluruhan.
- QR Code Generator.
- NFC Management.
- Device Management.
- Redirect Management.
- Google Review Analytics.
- Subscription, paket berlangganan, Payment Gateway.
- Customer Page.
- Multi-role tambahan (Manager, Staff, Admin Cabang, dsb).
- Social Login (Google, Facebook, dsb).
- Fitur bisnis lain yang tidak berhubungan langsung dengan Authentication.

**Aturan tegas:** jika sebuah task terasa "butuh" fitur di atas, **jangan membuatnya**. Catat sebagai *future consideration* di PRD dan laporkan ke manusia.

Satu-satunya pengecualian: **halaman status verifikasi** dan **daftar/review pengajuan bisnis minimal** untuk Super Admin — keduanya bagian dari verifikasi, bukan dashboard penuh. Batasnya dijelaskan di `docs/PRD_AUTH.md` §10.4–§10.5.

---

## 4. Tech Stack

### 4.1 Disetujui (Final)

| Layer | Teknologi | Catatan |
|---|---|---|
| Frontend + server | **Next.js** | App Router direkomendasikan; versi & konfigurasi ditentukan di Phase 0 |
| Auth | **Supabase Auth** | Email + password, email verification, recovery |
| Database | **Supabase PostgreSQL** | Migration via Supabase CLI (jika tersedia) atau SQL migration |
| Otorisasi data | **Supabase Row Level Security (RLS)** | Wajib aktif pada semua tabel aplikasi |
| Bahasa | **TypeScript** | `strict: true` |
| Styling | **Tailwind CSS + shadcn/ui** | Q-12; mendukung light/dark |
| Testing | **Vitest + Playwright** | Q-12; unit/integration + E2E |
| Email | **Resend** | Q-05; dipakai untuk verifikasi, undangan, reset |
| Rate limiting | **PostgreSQL (`auth_rate_limits`)** | Q-07; tanpa Redis |

### 4.2 Belum Diputuskan — **JANGAN DIPASANG TANPA KONFIRMASI**

- Versi Next.js / React / Node: gunakan **stable terbaru** saat Phase 0, lalu pin dan catat versi aktualnya. Jangan mengarang nomor versi di dokumen.
- Package manager (rekomendasi: npm).
- Form & validation library (rekomendasi: Zod; sesuaikan dengan pola shadcn/ui).
- Deployment target.

Jika sebuah dependency dibutuhkan untuk menyelesaikan task, **ajukan sebagai rekomendasi terlebih dahulu**, sertakan alasan, dan tunggu persetujuan.

### 4.3 Larangan Dependency

- Jangan menambahkan library yang menangani auth sendiri (NextAuth, Clerk, Lucia, dsb). Auth **wajib** Supabase Auth.
- Jangan menambahkan ORM yang menggantikan akses Supabase kecuali disetujui.
- Jangan menambahkan dependency hanya untuk satu baris util.

---

## 5. Arsitektur Autentikasi

### 5.1 Prinsip

1. **Supabase Auth adalah satu-satunya sumber identitas.** Password, hash, token verifikasi, dan sesi dikelola Supabase. **Jangan pernah** menyimpan password/hash di tabel aplikasi.
2. **Server adalah otoritas.** Setiap keputusan role, status verifikasi, dan kepemilikan data diverifikasi di server (server component, server action, route handler) **dan** di database (RLS).
3. **Proxy (Next.js 16; sebelumnya `middleware`) hanya untuk UX**, bukan kontrol keamanan. Proxy boleh melakukan redirect cepat, tetapi setiap akses data tetap harus lolos guard server + RLS.
4. **Tidak ada operasi sensitif dari client.** Pembuatan user, perubahan role, approval verifikasi, pembuatan undangan, dan penulisan audit log dilakukan di server dengan service role **hanya di server**.

### 5.2 Alur Tingkat Tinggi

```
Browser
  │
  ├─ GET /auth (login/register)  ──────────────► Server Component / Server Action
  │                                                   │
  │                                                   ├─► Supabase Auth (signIn / signUp / reset)
  │                                                   ├─► Postgres (profiles, businesses) via RLS
  │                                                   └─► audit_logs (service role, server only)
  │
  └─ GET /admin/* , /business/* ─► Proxy (redirect UX) ─► Server guard
                                                              ├─ session valid?
                                                              ├─ role sesuai?
                                                              ├─ email verified?
                                                              └─ business verification_status?
                                                                     │
                                                                     └─► Query data via Supabase (RLS aktif)
```

### 5.3 Klien Supabase yang Diizinkan

| Klien | Lokasi | Key | Kegunaan |
|---|---|---|---|
| Browser client | Client Component | anon key | Hanya operasi yang memang publik / session user |
| Server client | Server Component, Server Action, Route Handler | anon key + cookie sesi | Operasi atas nama user, RLS berlaku |
| Admin/service client | **Hanya** modul server khusus | service role key | Operasi sistem: bootstrap, invitation, audit, approval |

**Aturan:** service role client tidak boleh di-import oleh komponen client. `SUPABASE_SERVICE_ROLE_KEY` tidak boleh memiliki prefix `NEXT_PUBLIC_`.

### 5.4 Sesi

- Sesi disimpan di cookie (httpOnly, secure, sameSite sesuai rekomendasi Supabase SSR).
- Refresh sesi dilakukan di server, bukan hanya di client.
- Logout harus menghapus cookie sesi di server.
- **Remember me** mengatur persistensi cookie (session cookie vs cookie ber-`maxAge`). Masa berlaku refresh token tetap mengikuti konfigurasi project Supabase.
- **Reset password** memutus sesi di perangkat lain; sesi saat ini tetap aktif (Q-06).

---

## 6. Aturan Role

### 6.1 Hanya Dua Role

```
super_admin
business
```

**Dilarang menambah role lain** dalam bentuk apa pun (termasuk `manager`, `staff`, `owner`, `admin`, `user`, `guest`).

### 6.2 Sumber Kebenaran Role

- Role disimpan di `public.profiles.role` (enum `user_role`).
- Nilai default saat signup: **`business`**, di-set oleh trigger database — **bukan** dari metadata yang dikirim client.
- Role **tidak boleh** dibaca dari `user_metadata`, body request, query param, atau localStorage.
- Role **tidak boleh** diubah melalui UI. Perubahan role hanya boleh lewat proses server yang terdokumentasi (bootstrap), dan wajib tercatat di `audit_logs`.

### 6.3 Matriks Kewenangan

| Aksi | Anonim | Business (pending) | Business (verified) | Business (rejected/suspended) | Super Admin |
|---|---|---|---|---|---|
| Akses `/auth/*` | ✅ | ✅ | ✅ | ✅ | ✅ |
| Login | ✅ | ✅ | ✅ | ✅ | ✅ |
| Akses `/admin/*` | ❌ | ❌ | ❌ | ❌ | ✅ |
| Akses `/business/*` (fitur utama) | ❌ | ❌ | ✅ | ❌ | ❌ |
| Lihat status verifikasi sendiri | ❌ | ✅ | ✅ | ✅ | ✅ |
| Approve/reject/suspend bisnis | ❌ | ❌ | ❌ | ❌ | ✅ |
| Buat/revoke undangan | ❌ | ❌ | ❌ | ❌ | ✅ |
| Baca audit log | ❌ | ❌ | ❌ | ❌ | ✅ |

### 6.4 Super Admin

- Tidak dapat dibuat lewat registrasi publik.
- Akun awal dibuat lewat **bootstrap aman** (script server-side / SQL manual oleh operator), bukan endpoint HTTP publik.
- Membuat Super Admin tambahan hanya jika mekanisme terdokumentasi dan disetujui; default-nya **tidak ada UI untuk itu**.
- Super Admin tidak memiliki data bisnis sendiri; jangan membuat baris `businesses` untuk Super Admin.

---

## 7. Model Status: Akun vs Verifikasi Bisnis

**Dua konsep terpisah. Jangan digabung dalam satu kolom.**

| Konsep | Lokasi | Nilai | Arti |
|---|---|---|---|
| Status akun | `profiles.account_status` | `active`, `disabled` | Akun bisa/tidak bisa dipakai login |
| Verifikasi email | `auth.users.email_confirmed_at` | timestamp / null | Email sudah dikonfirmasi |
| Verifikasi bisnis | `businesses.verification_status` | `pending`, `verified`, `rejected`, `suspended` | Kelayakan bisnis mengakses fitur utama |

Aturan:

- Business dengan `account_status = 'disabled'` tidak boleh login / sesinya harus ditolak di server.
- `verification_status` **tidak** menentukan validitas akun; hanya menentukan akses fitur utama.
- Jangan membuat kolom gabungan seperti `status` di `profiles` yang mencampur verifikasi bisnis.
- Jangan menyimpan `email_verified` sebagai boolean duplikat; gunakan `auth.users.email_confirmed_at` sebagai sumber kebenaran.

---

## 8. Database Conventions

### 8.1 Umum

- Semua tabel aplikasi berada di schema `public`.
- Primary key: `uuid` dengan `gen_random_uuid()` (kecuali `profiles.id` yang mengikuti `auth.users.id`).
- Timestamp: `timestamptz not null default now()`.
- `updated_at` diperbarui via trigger, bukan dari client.
- Nama tabel: `snake_case`, plural.
- Nama kolom: `snake_case`.
- Enum PostgreSQL untuk nilai tertutup (`user_role`, `verification_status`, `account_status`).
- Foreign key wajib punya `on delete` yang eksplisit. Jangan biarkan default.
- Semua tabel yang menyimpan data bisnis/pengguna **wajib** `alter table ... enable row level security`.
- Index wajib untuk kolom yang dipakai filter/join rutin (status, owner, email, token hash).

### 8.2 Larangan

- ❌ Kolom password / password hash / salt di tabel mana pun.
- ❌ Menyimpan token undangan dalam bentuk plaintext.
- ❌ `security definer` function tanpa `set search_path = ''` (atau schema eksplisit).
- ❌ RLS policy dengan `using (true)` pada tabel sensitif.
- ❌ Tabel baru tanpa migration file.
- ❌ Mengubah migration yang sudah dijalankan — buat migration baru.

### 8.3 Tabel Wajib (ringkas — detail di PRD §13)

`profiles`, `businesses`, `business_verifications`, `business_invitations`, `audit_logs`.

Tambahan yang direkomendasikan (butuh konfirmasi): `ip_address` & `user_agent` pada `audit_logs`; tabel `auth_rate_limits` bila rate limiting disimpan di Postgres.

---

## 9. Security Rules (Non-Negotiable)

| ID | Aturan |
|---|---|
| SEC-001 | Role tidak pernah ditentukan dari input pengguna. |
| SEC-002 | Role tidak dapat diubah melalui frontend; kolom `role` tidak di-`grant update` ke `authenticated`. |
| SEC-003 | Service role key hanya di server; tidak pernah masuk bundle client. |
| SEC-004 | Semua operasi sensitif (approve, reject, suspend, invite, bootstrap) di server. |
| SEC-005 | RLS aktif di semua tabel; least privilege. |
| SEC-006 | Business hanya bisa membaca/mengubah data miliknya. |
| SEC-007 | Super Admin memiliki otorisasi khusus yang dicek di server + RLS. |
| SEC-008 | Rate limiting pada login, forgot password, register, accept-invitation. |
| SEC-009 | Anti user enumeration pada login & forgot password. |
| SEC-010 | Validasi URL (Google Maps / Google Review) di server, bukan hanya client. |
| SEC-011 | Audit log untuk aksi sensitif; append-only. |
| SEC-012 | Tidak mengekspos data bisnis/sensitif melalui API publik. |
| SEC-013 | Status verifikasi & role diperiksa ulang pada setiap akses fitur terlindungi. |
| SEC-014 | Token undangan divalidasi di server; disimpan sebagai hash; cukup entropi (≥ 32 byte acak). |
| SEC-015 | Token undangan sekali pakai; expiry dan revoke dihormati. |
| SEC-016 | Password tidak pernah dicatat di log atau audit metadata. |
| SEC-017 | Jangan pernah meminta password akun Google pengguna. |
| SEC-018 | Error ke client tidak boleh membocorkan detail internal (SQL error, stack trace, token). |
| SEC-019 | Secret dan dependency tidak di-commit ke repository. |
| SEC-020 | Header keamanan dasar diterapkan (HSTS, `X-Content-Type-Options`, `frame-ancestors`). |

**Jangan menyatakan sistem "aman" hanya karena memakai Supabase Auth.** Keamanan berasal dari RLS yang benar, guard server, validasi input, dan audit.

---

## 10. Coding Conventions

Berlaku setelah Phase 0 mengonfirmasi tooling. Jika repo sudah punya konvensi, **konvensi repo menang**.

### 10.1 Bahasa & Tipe

- TypeScript `strict`. Hindari `any`; gunakan `unknown` + narrowing.
- Tipe hasil query database harus eksplisit (generated types Supabase bila tersedia).
- Enum role/status didefinisikan **satu kali** di satu modul dan dipakai ulang. Jangan menulis string literal `'super_admin'` berulang di banyak file.

### 10.2 Batas Server/Client

- `'use client'` hanya untuk komponen yang benar-benar butuh interaktivitas.
- Mutasi data: Server Action atau Route Handler. **Bukan** `fetch` langsung dari client ke Supabase untuk operasi sensitif.
- Setiap Server Action wajib: validasi input → cek sesi → cek role → cek status → eksekusi → audit log → revalidate.
- Jangan mengoper service role client melewati props, context, atau import dari file yang bisa dibundel ke client.

### 10.3 Penamaan

| Entitas | Konvensi | Contoh |
|---|---|---|
| File komponen | `kebab-case.tsx` | `login-form.tsx` |
| Hook | `use-*.ts` | `use-theme.ts` |
| Server action | `actions.ts` per domain | `app/auth/actions.ts` |
| Validasi schema | `*.schema.ts` | `register.schema.ts` |
| Migration | `YYYYMMDDHHMMSS_description.sql` | `20261208120000_create_profiles.sql` |
| Konstanta role/status | `UPPER_SNAKE` | `USER_ROLES.BUSINESS` |

### 10.4 UI

- Bahasa UI: **Indonesia**, kecuali istilah teknis (email, password, login, dashboard).
- Login & Register dalam satu route `/auth` dengan tab/mode.
- Wajib mendukung Light / Dark / System mode.
- Wajib responsif: mobile, tablet, desktop.
- Aksesibilitas minimum: label terhubung ke input, `aria-live` untuk error, fokus terlihat, target tap ≥ 44px, kontras memadai.
- Desain: centered card, premium, clean, minimalis. Logo & nama platform = placeholder.

---

## 11. Validasi

- Validasi **selalu** dijalankan ulang di server, walaupun sudah ada di client.
- Skema validasi dipakai bersama client & server (satu sumber).
- Aturan minimum:

| Field | Aturan |
|---|---|
| Email | format valid, lowercase + trim, maks 254 karakter |
| Password | min 8 karakter (rekomendasi: 12), tidak boleh sama dengan email |
| Nama lengkap | 2–120 karakter, trim, tidak boleh kosong |
| Nomor HP | format Indonesia, normalisasi ke E.164 (`+62...`) |
| Nama bisnis | 2–160 karakter |
| Alamat | 10–500 karakter |
| `google_maps_url` | URL https, host harus domain Google Maps (`google.com/maps`, `maps.app.goo.gl`, `goo.gl/maps`) |
| `google_review_url` | URL https, host harus domain Google (`google.com`, `g.page`, `maps.app.goo.gl`) |
| Token undangan | string base64url, panjang sesuai spesifikasi, validasi format sebelum lookup |
| Alasan penolakan | wajib saat reject, 10–1000 karakter |
| Persetujuan T&C/Privacy | wajib `true` di server saat registrasi; tolak bila tidak |

- Normalisasi email ke lowercase sebelum lookup/insert.
- Tolak URL non-https.
- Jangan percaya `Content-Type`, `Referer`, atau hidden field untuk keputusan otorisasi.

---

## 12. Error Handling

### 12.1 Prinsip

- Pesan ke pengguna: jelas, singkat, Bahasa Indonesia, **tanpa** detail internal.
- Log server: detail lengkap (tanpa password/token).
- Jangan pernah mengembalikan pesan mentah Supabase ke UI jika bisa membocorkan keberadaan akun atau detail DB.

### 12.2 Pesan Standar

| Situasi | Pesan UI |
|---|---|
| Login gagal (email/password salah) | "Email atau password salah." |
| Email belum diverifikasi (kredensial benar) | "Verifikasi email Anda terlebih dahulu. Kami dapat mengirim ulang tautan verifikasi." |
| Akun disabled | "Akun Anda tidak aktif. Hubungi administrator." |
| Forgot password (email apa pun) | "Jika email terdaftar, kami telah mengirim tautan reset password." |
| Undangan tidak valid/kedaluwarsa | "Undangan tidak valid atau sudah kedaluwarsa." |
| Email tidak cocok dengan undangan | "Undangan ini ditujukan untuk email lain." |
| Akses ditolak (role salah) | Halaman 403 dengan pesan netral, bukan redirect diam-diam |
| Bisnis belum terverifikasi | Redirect ke halaman status verifikasi |

### 12.3 Pemetaan Error

- Buat satu modul pemetaan error (mis. `auth-errors.ts`) yang menerjemahkan kode Supabase → pesan UI + kode internal. Jangan menyebar `if (error.message.includes(...))` di banyak file.
- Error tak terduga → tampilkan pesan generik + `error_id` (uuid) untuk korelasi log.

---

## 13. Testing Requirements

Test runner: **Vitest** (unit & integration) dan **Playwright** (E2E).

### 13.1 Wajib Ada Sebelum Fase 7 dianggap selesai

| Area | Cakupan minimum |
|---|---|
| Unit | Validasi skema, pemetaan error, helper role/status, hashing token |
| Integration | Register → verify → pending; login → redirect per role/status |
| Role access | Matriks §6.3 diuji otomatis (super_admin, business verified, pending, rejected, suspended, anonim) |
| RLS | Business A tidak bisa baca/ubah data Business B; business tidak bisa update `role`; business tidak bisa baca `business_invitations` |
| Invitation | valid, kedaluwarsa, sudah dipakai, di-revoke, email mismatch |
| Verification | approve, reject + alasan, suspend, riwayat |
| Security | service role key tidak ada di bundle client; rate limit aktif; tidak ada enumerasi |

### 13.2 Aturan Test

- Setiap bug fix wajib disertai test regresi.
- Test RLS harus memakai user nyata (bukan service role) untuk membuktikan policy bekerja.
- Jangan menonaktifkan RLS atau memakai service role untuk "membuat test lulus".

---

## 14. Aturan Perubahan File

### 14.1 Sebelum Mengubah

1. Baca file yang akan diubah **seluruhnya** (atau bagian relevan).
2. Cari pola serupa yang sudah ada di repo dan ikuti.
3. Cek apakah ada perubahan lokal yang belum di-commit — jangan menimpa pekerjaan manusia.
4. Pastikan perubahan masih di dalam scope §3.1.

### 14.2 Saat Mengubah

- Perubahan sekecil mungkin untuk mencapai acceptance criteria task.
- Jangan melakukan refactor besar, rename massal, atau reformat seluruh file yang tidak diminta.
- Jangan menghapus komentar, kode, atau file yang tidak kamu pahami — tanyakan dulu.
- Jangan mengubah konfigurasi global (tsconfig, eslint, next.config, CI) tanpa persetujuan.
- Jangan mengubah migration yang sudah dijalankan.
- Satu task = satu fokus. Jangan mencampur task berbeda dalam satu perubahan.

### 14.3 Setelah Mengubah

- Jalankan lint, typecheck, dan test yang tersedia.
- Laporkan: file yang diubah, alasan, hasil test, dan risiko.
- Perbarui status checklist di `docs/TASKS_AUTH.md` hanya jika acceptance criteria benar-benar terpenuhi.

---

## 15. Definition of Done (per Task)

Sebuah task hanya boleh ditandai selesai jika **semua** terpenuhi:

- [ ] Acceptance criteria di `docs/TASKS_AUTH.md` terpenuhi.
- [ ] Validasi server-side ada (bukan hanya client).
- [ ] Otorisasi server-side + RLS relevan sudah diterapkan.
- [ ] Audit log ditulis untuk aksi sensitif.
- [ ] Tidak ada secret yang bocor ke client.
- [ ] Lint & typecheck bersih.
- [ ] Test relevan lulus (atau test ditambahkan).
- [ ] Tidak ada fitur di luar scope yang ikut diimplementasikan.
- [ ] Dokumentasi diperbarui bila perilaku menyimpang dari PRD (dan penyimpangan disetujui).

---

## 16. Larangan Eksplisit untuk AI Agent

1. ❌ Jangan mulai coding sebelum dokumentasi disetujui manusia.
2. ❌ Jangan mengimplementasikan fitur di luar scope §3.1.
3. ❌ Jangan menambah role ketiga.
4. ❌ Jangan membuat endpoint registrasi Super Admin.
5. ❌ Jangan menyimpan password di database aplikasi.
6. ❌ Jangan menaruh service role key di kode client atau variabel `NEXT_PUBLIC_*`.
7. ❌ Jangan mengandalkan middleware/UI untuk otorisasi.
8. ❌ Jangan memakai `user_metadata` untuk menentukan role.
9. ❌ Jangan mematikan RLS demi kemudahan development.
10. ❌ Jangan membuat halaman dashboard penuh.
11. ❌ Jangan mengarang struktur repo, versi, atau dependency.
12. ❌ Jangan mengklaim selesai tanpa menjalankan verifikasi yang tersedia.
13. ❌ Jangan meminta atau menyimpan password akun Google pengguna.

---

## 17. Kapan Harus Berhenti dan Bertanya

Berhenti, laporkan, dan tunggu konfirmasi jika:

- Repository berbeda dari hasil inspeksi §1.
- Task membutuhkan dependency/versi baru.
- Task membutuhkan keputusan produk yang belum ada di PRD.
- Ada konflik antara PRD, TASKS, dan AGENTS.
- Perubahan berpotensi menghapus atau menimpa pekerjaan manusia.
- Acceptance criteria tidak bisa dicapai tanpa melanggar aturan keamanan.
- Ada kebutuhan fitur di luar scope.

---

## 18. Referensi

| Dokumen | Isi |
|---|---|
| `docs/PRD_AUTH.md` | Requirement lengkap, ID requirement, user flow, acceptance criteria |
| `docs/TASKS_AUTH.md` | Task per fase, dependency, acceptance criteria, status |

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->

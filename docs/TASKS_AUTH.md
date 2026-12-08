# TASKS — Authentication & Business Verification

**Versi:** 1.0 (Draft)
**Tanggal:** 2026-12-08
**Status:** Semua task `todo` — belum ada implementasi
**Dokumen terkait:** `AGENTS.md`, `docs/PRD_AUTH.md`

---

## Cara Pakai Dokumen Ini

1. Kerjakan **berurutan per fase**. Jangan melompati fase tanpa persetujuan manusia.
2. Satu sesi kerja = satu task. Jangan menggabungkan task.
3. Tandai selesai hanya jika **seluruh** acceptance criteria terpenuhi dan `AGENTS.md` §15 (Definition of Done) terpenuhi.
4. Jika acceptance criteria tidak bisa dicapai tanpa keputusan baru → **berhenti dan tanya**, jangan berasumsi.
5. Perbarui kolom Status: `todo` → `in-progress` → `done` (atau `blocked` + alasan).

**Prioritas:** `P0` = blocker/fondasi, `P1` = inti fitur, `P2` = penyempurnaan.
**Estimasi:** S/M/L (kasar, untuk perencanaan, bukan komitmen).

### Ringkasan Progres

| Fase | Jumlah Task | Selesai | Status Fase |
|---|---|---|---|
| Phase 0 — Repository Inspection | 4 | 4 | done |
| Phase 1 — Authentication Foundation | 9 | 3 | in-progress (T-104/T-105) |
| Phase 2 — Login UI | 10 | 0 | todo |
| Phase 3 — Business Registration | 7 | 0 | todo |
| Phase 4 — Invitation System | 8 | 0 | todo |
| Phase 5 — Business Verification | 9 | 0 | todo |
| Phase 6 — Authorization & Security | 8 | 0 | todo |
| Phase 7 — Testing & Validation | 8 | 0 | todo |
| **Total** | **63** | **7** | |

> Jumlah di atas adalah jumlah task aktual di bawah. Perbarui bila ada task ditambah/dipecah.

---

## Phase 0 — Repository Inspection

**Tujuan:** memahami kondisi nyata repository sebelum menulis kode.
**Gate:** Phase 1 tidak boleh dimulai sebelum hasil Phase 0 dilaporkan dan dikonfirmasi manusia.

### T-001 — Inspeksi struktur project

- **DReskripsi:** Petakan isi repository: direktori, file konfigurasi, keberadaan `app/`/`pages/`/`src/`, file route, layout, dan struktur komponen. Catat fakta, bukan asumsi.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** —
- **Acceptance Criteria:**
  - [x] Daftar direktori dan file kunci terdokumentasi.
  - [x] Diketahui apakah memakai App Router atau Pages Router.
  - [x] Diketahui apakah ada `src/` dan konvensi penamaan file yang berlaku.
  - [x] Tidak ada file diubah pada task ini.
- **Status:** `done`

### T-002 — Inspeksi framework, versi, dan dependency

- **Deskripsi:** Baca `package.json` (jika ada), lockfile, `tsconfig.json`, `next.config.*`. Catat versi Next.js, React, Node engines, TypeScript, serta package manager yang dipakai.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-001
- **Acceptance Criteria:**
  - [x] Versi Next.js, React, TypeScript, dan Node tercatat.
  - [x] Package manager teridentifikasi dari lockfile.
  - [x] Daftar dependency relevan auth/validasi/testing/style tercatat.
  - [x] Jika `package.json` tidak ada, dicatat eksplisit sebagai "greenfield".
- **Status:** `done`

### T-003 — Inspeksi konfigurasi Supabase yang ada

- **Deskripsi:** Cek keberadaan folder `supabase/`, migration, `config.toml`, helper client Supabase, variabel environment yang dipakai, dan policy RLS yang sudah ada.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-001
- **Acceptance Criteria:**
  - [x] Diketahui apakah Supabase CLI sudah dikonfigurasi.
  - [x] Daftar migration yang sudah ada tercatat (jika ada).
  - [x] Diketahui nama variabel env yang sudah dipakai (tanpa menampilkan nilainya).
  - [x] Diketahui apakah ada tabel/policy yang sudah dibuat.
- **Status:** `done`

### T-004 — Inspeksi pola coding & tooling, lalu laporkan

- **Deskripsi:** Identifikasi pola yang sudah dipakai: styling, form handling, error handling, struktur server action/route handler, linter, formatter, test runner. Susun laporan temuan dan implikasinya terhadap PRD.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-001, T-002, T-003
- **Acceptance Criteria:**
  - [x] Pola styling, form, dan error handling terdokumentasi.
  - [x] Linter/formatter/test runner yang tersedia tercatat.
  - [x] Konflik antara rencana PRD dan kondisi repo diidentifikasi.
  - [x] Laporan disampaikan ke manusia dan persetujuan diperoleh sebelum Phase 1.
  - [x] `AGENTS.md` §1 diperbarui bila kondisi repo berbeda dari hasil inspeksi awal.
- **Status:** `done`

---

## Phase 1 — Authentication Foundation

**Tujuan:** fondasi Supabase Auth, session, profiles, dan validasi role.
**Prasyarat:** Phase 0 selesai & disetujui.

### T-101 — Konfigurasi environment & validasi env

- **Deskripsi:** Definisikan variabel env yang dibutuhkan: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` (key publishable Supabase), `SUPABASE_SERVICE_ROLE_KEY` (secret, server-only), `RESEND_API_KEY` (server-only), serta `NEXT_PUBLIC_APP_URL`. Buat `.env.example` tanpa nilai rahasia dan validasi env saat startup.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-004
- **Acceptance Criteria:**
  - [x] `.env.example` memuat semua variabel yang dibutuhkan, tanpa secret nyata.
  - [x] `.env.example` memuat `RESEND_API_KEY` sebagai variabel server-only.
  - [x] Service role key **tidak** berprefix `NEXT_PUBLIC_`.
  - [ ] Aplikasi gagal cepat dengan pesan jelas bila env wajib tidak ada.
  - [x] `.env*` nyata tidak ter-commit (cek `.gitignore`).
- **Status:** `done`
- **Requirements:** SEC-003, SEC-019, NFR-008

### T-102 — Setup Supabase client (browser, server, admin)

- **Deskripsi:** Buat tiga factory client sesuai `AGENTS.md` §5.3: browser client, server client berbasis cookie, dan admin client dengan service role yang hanya dapat di-import dari modul server.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-101
- **Acceptance Criteria:**
  - [x] Browser client hanya memakai anon key.
  - [x] Server client membaca/menulis cookie sesi.
  - [x] Admin client diberi guard (mis. `import 'server-only'`) dan tidak dapat dibundel ke client.
  - [x] Tidak ada file komponen client yang meng-import admin client.
  - [x] Build tidak gagal karena import server-only.
- **Status:** `done`
- **Requirements:** SEC-003, SEC-004

### T-103 — Session management & refresh di server

- **Deskripsi:** Implementasikan pembacaan sesi di server, refresh token, dan propagasi cookie. Sediakan helper `getSession()` / `getUser()` yang dipakai seluruh aplikasi.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-102
- **Acceptance Criteria:**
  - [x] Sesi dapat dibaca di Server Component.
  - [x] Refresh token terjadi di server dan cookie diperbarui.
  - [x] Helper mengembalikan `null` jika tidak ada sesi (tidak throw).
  - [x] Tidak ada dependensi pada `localStorage` untuk status login.
- **Status:** `done`
- **Requirements:** AUTH-008, AUTH-R05, NFR-008

### T-104 — Migration enum & tabel `profiles`

- **Deskripsi:** Buat migration untuk enum `user_role`, `account_status`, `verification_status`, fungsi `set_updated_at()`, tabel `profiles`, unique index `lower(email)`, dan trigger `updated_at`.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-101
- **Acceptance Criteria:**
  - [ ] Migration dapat dijalankan dari database kosong.
  - [ ] `profiles.id` ber-FK ke `auth.users(id)` `on delete cascade`.
  - [ ] `role` default `business`, `account_status` default `active`.
  - [ ] Tidak ada kolom password di tabel mana pun.
  - [ ] Unique index `lower(email)` ada.
  - [ ] `updated_at` berubah otomatis saat update.
- **Catatan:** Migration dibuat di `supabase/migrations/20261208172000_create_profiles.sql`, **belum diterapkan** ke database karena kredensial DB/akses Supabase belum tersedia.
- **Status:** `in-progress`
- **Requirements:** DB §13.2, AUTH-007

### T-105 — Trigger `handle_new_user` & sinkronisasi profil

- **Deskripsi:** Buat trigger pada `auth.users` yang membuat baris `profiles` dengan role hardcoded `business` dan email dari `auth.users`, tanpa membaca role dari metadata.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-104
- **Acceptance Criteria:**
  - [ ] User baru di `auth.users` otomatis punya baris `profiles`.
  - [ ] Role selalu `business`; metadata client tidak memengaruhi role.
  - [ ] Email tersimpan lowercase dan konsisten dengan `auth.users`.
  - [ ] Trigger tidak gagal jika `full_name` belum tersedia (pakai nilai aman/placeholder sesuai keputusan).
  - [ ] Fungsi `security definer` menyetel `search_path` secara eksplisit.
- **Catatan:** Trigger sudah ditulis dalam migration yang sama; verifikasi runtime menunggu DB tersedia.
- **Status:** `in-progress`
- **Requirements:** SEC-001, REG-005, AGENTS §6.2

### T-106 — Helper otorisasi: role & status

- **Deskripsi:** Buat konstanta dan tipe role/status satu sumber, serta helper server: `requireAuth()`, `requireRole()`, `requireVerifiedBusiness()`, `getProfileContext()`. Sertakan dukungan SQL: `is_super_admin()` dan `current_business_id()` untuk RLS.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-104, T-103
- **Acceptance Criteria:**
  - [ ] Role/status didefinisikan satu kali dan dipakai ulang (tidak ada literal tersebar).
  - [ ] `requireRole('super_admin')` menolak role lain di server.
  - [ ] `requireVerifiedBusiness()` menolak status selain `verified`.
  - [ ] Helper mengembalikan hasil terstruktur (bukan redirect implisit) agar dapat dipakai di halaman & action.
  - [ ] Function SQL `security definer` memakai `search_path` eksplisit.
- **Status:** `todo`
- **Requirements:** ACC-001..ACC-009, SEC-012

### T-107 — Bootstrap Super Admin (aman, tanpa endpoint publik)

- **Deskripsi:** Sediakan prosedur server-side/SQL untuk membuat akun Super Admin pertama beserta baris `profiles` dengan role `super_admin`, termasuk audit log. Tidak boleh ada route HTTP publik.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-105
- **Acceptance Criteria:**
  - [ ] Prosedur terdokumentasi dan dapat dijalankan operator.
  - [ ] Tidak ada route/endpoint HTTP untuk membuat Super Admin.
  - [ ] Role diset eksplisit di server, bukan dari input user.
  - [ ] Aksi tercatat di `audit_logs`.
  - [ ] Dijelaskan cara verifikasi hasil (query cek role).
  - [ ] Tidak ada mekanisme undangan/pembuatan Super Admin tambahan pada fase ini (Q-09).
- **Status:** `todo`
- **Requirements:** §6.4 AGENTS, ACC-007

### T-108 — Halaman `/auth` dasar (layout + shell)

- **Deskripsi:** Bangun route `/auth` dengan layout centered card menggunakan **Tailwind CSS + shadcn/ui** (Q-12), slot logo/nama platform placeholder, dan wadah untuk mode login/register. Belum ada logika auth.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-004
- **Acceptance Criteria:**
  - [ ] Render di desktop, tablet, mobile tanpa overflow.
  - [ ] Struktur mendukung dua mode (login/register) via tab.
  - [ ] Elemen placeholder logo & nama platform ada.
  - [ ] Tidak ada logika autentikasi di task ini.
- **Status:** `todo`
- **Requirements:** UI §10.1, UI-* , AC-UI-01

### T-109 — Theme switcher (Light/Dark/System)

- **Deskripsi:** Implementasikan pemilih tema dengan persistensi dan tanpa flash tema salah saat load.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-108
- **Acceptance Criteria:**
  - [ ] Tiga opsi berfungsi: light, dark, system.
  - [ ] Preferensi bertahan setelah reload.
  - [ ] `system` mengikuti perubahan OS secara live.
  - [ ] Tidak ada FOUC/flash tema salah.
  - [ ] Pilihan dapat dioperasikan via keyboard dan punya label aksesibel.
- **Status:** `todo`
- **Requirements:** NFR-002, UI-006, AC-UI-02

---

## Phase 2 — Login UI

**Tujuan:** login end-to-end dengan validasi, remember me, dan redirect berbasis role/status.

### T-201 — Skema validasi login

- **Deskripsi:** Buat skema validasi login yang dipakai bersama client & server (email format + normalisasi, password wajib).
- **Prioritas:** P1
- **Estimasi:** S
- **Dependencies:** T-108
- **Acceptance Criteria:**
  - [ ] Email di-trim & lowercase sebelum dipakai.
  - [ ] Email tidak valid dan password kosong menghasilkan error terstruktur.
  - [ ] Skema yang sama dipakai di client dan server action.
  - [ ] Ada unit test untuk kasus valid/invalid.
- **Status:** `todo`
- **Requirements:** AUTH-R03, AGENTS §11

### T-202 — Form login (email, password, remember me)

- **Deskripsi:** Bangun form login dengan field email, password, checkbox remember me, tombol Masuk, dan state loading.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-201
- **Acceptance Criteria:**
  - [ ] Label terhubung ke input; autocomplete `email` / `current-password`.
  - [ ] Submit disabled saat loading; double submit dicegah.
  - [ ] Enter di field password men-submit.
  - [ ] Fokus awal di field email.
  - [ ] Error per-field ditampilkan dan diumumkan (`aria-live`).
- **Status:** `todo`
- **Requirements:** UI-001..UI-005, AC-UI-05

### T-203 — Show/hide password

- **Deskripsi:** Tambahkan tombol toggle visibilitas password dengan label aksesibel dan state yang jelas.
- **Prioritas:** P1
- **Estimasi:** S
- **Dependencies:** T-202
- **Acceptance Criteria:**
  - [ ] Toggle mengubah `type` antara password dan text.
  - [ ] `aria-label` berubah sesuai state ("Tampilkan/Sembunyikan password").
  - [ ] Dapat dioperasikan via keyboard.
  - [ ] Nilai password tidak hilang saat toggle.
- **Status:** `todo`
- **Requirements:** AC-UI-03

### T-204 — Server action login & pemetaan error

- **Deskripsi:** Implementasikan server action login: validasi → `signInWithPassword` → cek `account_status` → cek verifikasi email → tentukan redirect. Buat modul pemetaan error Supabase → pesan Indonesia.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-106, T-202
- **Acceptance Criteria:**
  - [ ] Kredensial salah → "Email atau password salah." (tanpa membedakan email ada/tidak).
  - [ ] Kredensial benar + email belum verifikasi → opsi kirim ulang verifikasi.
  - [ ] `account_status = disabled` → ditolak + pesan standar.
  - [ ] Error Supabase mentah tidak diteruskan ke UI.
  - [ ] Audit log `auth.login.success` / `auth.login.failed` ditulis.
  - [ ] Password tidak pernah masuk log.
- **Status:** `todo`
- **Requirements:** AUTH-001, AUTH-009, AUTH-011, SEC-009, SEC-014, SEC-016, AUD-001

### T-205 — Redirect berbasis role & status setelah login

- **Deskripsi:** Implementasikan logika redirect pasca-login sesuai PRD §10.8, termasuk validasi `next` param agar hanya path internal.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-204
- **Acceptance Criteria:**
  - [ ] `super_admin` → `/admin`.
  - [ ] `business` verified → `/business`.
  - [ ] `business` pending/rejected/suspended → `/business/verification-status`.
  - [ ] Email belum verifikasi → halaman status verifikasi (mode verifikasi email).
  - [ ] `next` ke domain eksternal ditolak.
- **Status:** `todo`
- **Requirements:** ROUTE-003/§10.8, EC-21, AC-AUTH-01

### T-206 — Remember me / persistensi sesi

- **Deskripsi:** Hubungkan checkbox remember me ke persistensi cookie sesi (session cookie vs cookie ber-`maxAge`).
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-204
- **Acceptance Criteria:**
  - [ ] Tanpa remember me → cookie sesi (hilang saat browser ditutup).
  - [ ] Dengan remember me → cookie persisten dengan `maxAge`.
  - [ ] Cookie `httpOnly`, `secure` (di produksi), `sameSite` sesuai rekomendasi.
  - [ ] Pilihan tidak memperluas hak akses.
  - [ ] Perilaku diverifikasi minimal secara manual dan didokumentasikan.
- **Status:** `todo`
- **Requirements:** AUTH-004, AUTH-R07, AC-AUTH-05

### T-207 — Logout

- **Deskripsi:** Implementasikan logout server-side yang menghapus sesi & cookie, menulis audit log, dan mengarahkan ke `/auth`.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-103
- **Acceptance Criteria:**
  - [ ] Logout menghapus cookie sesi di server.
  - [ ] Setelah logout, akses route terlindungi → redirect `/auth`.
  - [ ] Audit log `auth.logout` ditulis.
  - [ ] Logout dapat dipanggil dari area admin maupun business (komponen bersama).
- **Status:** `todo`
- **Requirements:** AUTH-003, AUD-001, AC-AUTH-04

### T-208 — Halaman forgot password

- **Deskripsi:** Buat `/auth/forgot-password`: form email, pemanggilan recovery Supabase, dan pesan netral.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-204
- **Acceptance Criteria:**
  - [ ] Pesan sukses identik untuk email terdaftar dan tidak terdaftar.
  - [ ] Rate limit diterapkan (dihubungkan pada T-604).
  - [ ] Tautan kembali ke `/auth` tersedia.
  - [ ] Audit log `auth.password.reset_requested` ditulis (tanpa membocorkan keberadaan akun ke UI).
- **Status:** `todo`
- **Requirements:** AUTH-005, SEC-009, AUD-001, AC-AUTH-06

### T-209 — Halaman reset password

- **Deskripsi:** Buat `/auth/reset-password`: validasi sesi/token recovery di server, form password baru + konfirmasi, update password, redirect ke `/auth`.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-208
- **Acceptance Criteria:**
  - [ ] Token/sesi recovery divalidasi di server sebelum form aktif.
  - [ ] Token kedaluwarsa/tidak valid ditolak dengan pesan jelas + tautan ke forgot password.
  - [ ] Password baru memenuhi aturan AUTH-R01 dan konfirmasi harus sama.
  - [ ] Password tidak pernah di-log.
  - [ ] Audit log `auth.password.reset` ditulis.
- **Status:** `todo`
- **Requirements:** AUTH-006, AUTH-R08, EC-17, AUD-001, AC-AUTH-07/08

### T-210 — Route teknis `/auth/callback` & `/auth/verify-email`

- **Deskripsi:** Buat route callback untuk menukar token verifikasi email/recovery menjadi sesi, serta halaman "cek email" dengan aksi kirim ulang verifikasi.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-103
- **Acceptance Criteria:**
  - [ ] Token verifikasi email diproses di server dan menghasilkan sesi yang valid.
  - [ ] Token tidak valid/kedaluwarsa → halaman error dengan opsi kirim ulang.
  - [ ] Tautan yang dibuka dua kali menghasilkan pesan "sudah terverifikasi", bukan error 500.
  - [ ] Kirim ulang verifikasi memiliki rate limit.
  - [ ] Audit log `auth.email.verified` ditulis.
- **Status:** `todo`
- **Requirements:** REG-006, AUTH-002, EC-03, EC-04, AUD-001

---

## Phase 3 — Business Registration

**Tujuan:** registrasi mandiri end-to-end hingga status `pending`.

### T-301 — Migration tabel `businesses`

- **Deskripsi:** Buat tabel `businesses` sesuai PRD §13.3, termasuk check constraint panjang field, unique `owner_id`, dan index status.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-104
- **Acceptance Criteria:**
  - [ ] Tabel dibuat dengan seluruh kolom & constraint PRD §13.3.
  - [ ] `owner_id` FK ke `profiles(id)` `on delete restrict`.
  - [ ] `verification_status` default `pending`.
  - [ ] Unique index `owner_id` ada (satu bisnis per owner — final).
  - [ ] Index pada `verification_status` ada.
- **Status:** `todo`
- **Requirements:** DB §13.3, REG-011

### T-302 — Skema validasi registrasi (akun + bisnis)

- **Deskripsi:** Buat skema validasi terpisah untuk bagian akun dan bagian bisnis, termasuk validasi domain Google Maps/Review.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-201
- **Acceptance Criteria:**
  - [ ] Field akun: nama lengkap, email, nomor HP, password, konfirmasi password.
  - [ ] Field bisnis: nama bisnis, alamat, `google_maps_url`, `google_review_url`.
  - [ ] URL non-https ditolak.
  - [ ] Host di luar domain Google ditolak.
  - [ ] Nomor HP dinormalisasi ke format `+62`.
  - [ ] Unit test mencakup minimal 8 kasus (valid + tiap aturan gagal).
- **Status:** `todo`
- **Requirements:** REG-002/003, SEC-010, AGENTS §11

### T-303 — UI registrasi (dua bagian terpisah)

- **Deskripsi:** Bangun mode registrasi di `/auth` dengan dua bagian jelas: Informasi Akun dan Informasi Bisnis, termasuk validasi inline dan indikator ketentuan password.
- **Prioritas:** P1
- **Estimasi:** L
- **Dependencies:** T-108, T-302
- **Acceptance Criteria:**
  - [ ] Dua bagian dipisahkan secara visual dan semantik (`fieldset`/legend).
  - [ ] Error inline per-field tampil setelah blur/submit.
  - [ ] Ketentuan password terlihat sebelum submit.
  - [ ] Checkbox Syarat & Ketentuan / Kebijakan Privasi wajib dicentang; submit diblokir bila belum.
  - [ ] Tab login/register dapat ditukar tanpa kehilangan state yang seharusnya dipertahankan.
  - [ ] Responsif dan aksesibel (label, fokus, urutan tab).
- **Status:** `todo`
- **Requirements:** REG-001, UI-010/011/013, AC-REG-02

### T-304 — Server action registrasi (user + profil + bisnis)

- **Deskripsi:** Implementasikan registrasi di server: `signUp` Supabase Auth → profil dibuat via trigger → insert `businesses` (`pending`) → audit log → kirim verifikasi. Tangani duplikasi email secara netral.
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-105, T-301, T-302, T-210
- **Acceptance Criteria:**
  - [ ] User auth, profil, dan bisnis dibuat konsisten (jika satu gagal, tidak ada data setengah jadi — gunakan kompensasi/transaksi sesuai kemampuan).
  - [ ] `role` selalu `business`; tidak dapat dikirim dari form.
  - [ ] `businesses.owner_id` diambil dari user auth yang baru dibuat, bukan dari input form.
  - [ ] Registrasi ditolak di server bila checkbox T&C/Privacy tidak disetujui.
  - [ ] Duplikasi email tidak membocorkan status akun.
  - [ ] Audit log `business.registered` ditulis.
  - [ ] Rate limit registrasi diterapkan.
  - [ ] Tidak ada password yang tersimpan di tabel aplikasi.
- **Status:** `todo`
- **Requirements:** REG-004/005/009/010, SEC-001, AUD-001

### T-305 — Halaman konfirmasi setelah registrasi

- **Deskripsi:** Setelah submit, tampilkan layar "Cek email Anda" dengan email terdaftar dan tombol kirim ulang verifikasi.
- **Prioritas:** P1
- **Estimasi:** S
- **Dependencies:** T-303, T-304
- **Acceptance Criteria:**
  - [ ] Email tujuan ditampilkan.
  - [ ] Tombol kirim ulang berfungsi dan memiliki rate limit.
  - [ ] Tidak ada auto-login sebelum email terverifikasi.
  - [ ] Tersedia tautan kembali ke login.
- **Status:** `todo`
- **Requirements:** REG-006, AUTH-R12, UI-012

### T-306 — Guard aktivasi: email belum terverifikasi

- **Deskripsi:** Terapkan pengecekan `email_confirmed_at` pada guard server sehingga Business belum verifikasi tidak dapat menyelesaikan aktivasi atau mengakses fitur utama.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-106, T-210
- **Acceptance Criteria:**
  - [ ] Business belum verifikasi → diarahkan ke halaman status verifikasi (mode verifikasi email).
  - [ ] Pengecekan terjadi di server, bukan hanya UI.
  - [ ] Setelah verifikasi, status berpindah ke "menunggu review" tanpa data ganda.
  - [ ] Ada test untuk kondisi belum/sudah verifikasi.
- **Status:** `todo`
- **Requirements:** REG-007, ACC-002, AC-REG-04/05

### T-307 — Halaman status verifikasi (dasar)

- **Deskripsi:** Buat `/business/verification-status` yang menampilkan status bisnis, penjelasan singkat, alasan penolakan (jika ada), dan aksi sesuai status.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-301, T-306
- **Acceptance Criteria:**
  - [ ] Empat status tampil dengan teks yang benar.
  - [ ] Alasan penolakan tampil untuk status `rejected`.
  - [ ] Halaman bukan dashboard (tanpa statistik/navigasi fitur).
  - [ ] Business hanya dapat melihat status bisnisnya sendiri (RLS).
  - [ ] Tidak ada data bisnis lain yang bocor.
- **Status:** `todo`
- **Requirements:** UI §10.4, ACC-003/005/006, SEC-006

---

## Phase 4 — Invitation System

**Tujuan:** undangan Super Admin end-to-end, aman dan sekali pakai.

### T-401 — Migration tabel `business_invitations`

- **Deskripsi:** Buat tabel `business_invitations` sesuai PRD §13.5: `token_hash` unik, `expires_at`, `accepted_at`, `revoked_at`, `created_by`, dan partial unique index email aktif.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-104
- **Acceptance Criteria:**
  - [ ] Tabel sesuai PRD §13.5.
  - [ ] `token_hash` unique.
  - [ ] Partial unique index mencegah dua undangan aktif untuk email sama.
  - [ ] Index `email` dan `expires_at` ada.
  - [ ] `created_by` FK ke `profiles(id)`.
- **Status:** `todo`
- **Requirements:** DB §13.5, INV-002/003/012

### T-402 — Util token undangan (generate + hash)

- **Deskripsi:** Buat util server untuk membuat token acak (≥ 32 byte), meng-hash (SHA-256), membandingkan secara aman, dan memvalidasi format token sebelum lookup.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-401
- **Acceptance Criteria:**
  - [ ] Token dihasilkan dari CSPRNG.
  - [ ] Hanya hash yang disimpan di DB.
  - [ ] Token plaintext tidak pernah di-log.
  - [ ] Validasi format dilakukan sebelum query DB.
  - [ ] Unit test: panjang, entropi/format, determinisme hash, token invalid.
- **Status:** `todo`
- **Requirements:** INV-002/011, SEC-014

### T-403 — Server action membuat undangan

- **Deskripsi:** Implementasikan pembuatan undangan oleh Super Admin: cek role server → validasi email → revoke undangan aktif lama → simpan hash + expiry → audit log.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-402, T-106
- **Acceptance Criteria:**
  - [ ] Hanya `super_admin` dapat membuat undangan (dicek di server).
  - [ ] Undangan aktif lama untuk email sama di-revoke.
  - [ ] `expires_at` default 7 hari (dapat dikonfigurasi).
  - [ ] Audit log `invitation.created` ditulis.
  - [ ] Email divalidasi & dinormalisasi.
- **Status:** `todo`
- **Requirements:** INV-001/012, SEC-007, AUD-002

### T-404 — Pengiriman email undangan

- **Deskripsi:** Integrasikan **Resend** (Q-05) sebagai pengirim email transaksional dan kirim tautan `/auth/accept-invitation?token=...`. Konfigurasi dapat berupa Resend API langsung atau SMTP Resend di project Supabase — pilih satu dan dokumentasikan.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-403
- **Acceptance Criteria:**
  - [ ] Email terkirim dengan tautan yang benar.
  - [ ] Kegagalan kirim dicatat di log & dilaporkan ke Super Admin.
  - [ ] Token tidak muncul di log atau metadata audit.
  - [ ] Tidak ada kredensial provider di client.
  - [ ] Domain pengirim terverifikasi di Resend (O-03).
- **Status:** `todo`
- **Requirements:** INV-013, EC-20, SEC-003

### T-405 — Validasi token undangan di server

- **Deskripsi:** Buat logika validasi terpusat: cek ada, belum accepted, belum revoked, belum expired, dan email cocok dengan sesi.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-402
- **Acceptance Criteria:**
  - [ ] Semua kondisi diuji: valid, expired, accepted, revoked, tidak ada.
  - [ ] Respons tidak membocorkan apakah token pernah ada.
  - [ ] Perbandingan email case-insensitive.
  - [ ] Tidak ada token plaintext di response/log.
- **Status:** `todo`
- **Requirements:** INV-005/006/007/011, EC-05/06/07/08

### T-406 — Halaman penerimaan undangan

- **Deskripsi:** Bangun `/auth/accept-invitation`: tampilkan email undangan read-only, form password + profil (+ data bisnis bila belum ada), dan state error yang sesuai.
- **Prioritas:** P1
- **Estimasi:** L
- **Dependencies:** T-405, T-303
- **Acceptance Criteria:**
  - [ ] Email undangan read-only (tidak dapat diubah).
  - [ ] State valid/expired/used/revoked/mismatch ditampilkan dengan benar.
  - [ ] Jika belum login, diarahkan login/daftar dengan email terkunci.
  - [ ] Form memakai skema validasi yang sama dengan registrasi.
  - [ ] Layout konsisten dengan halaman auth lain.
- **Status:** `todo`
- **Requirements:** UI §10.6, INV-007/008

### T-407 — Server action penerimaan undangan

- **Deskripsi:** Implementasikan penerimaan: set password, lengkapi profil, buat bisnis `pending` bila belum ada, tandai `accepted_at`, audit log.
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-406, T-304
- **Acceptance Criteria:**
  - [ ] Hanya dapat dipakai sekali; percobaan kedua ditolak.
  - [ ] Jika email sesi ≠ email undangan → ditolak sebelum perubahan data.
  - [ ] `accepted_at` terisi atomik (aman terhadap double submit).
  - [ ] Profil & bisnis terbentuk; `verification_status = pending`.
  - [ ] Audit log `invitation.accepted` ditulis.
  - [ ] Undangan yang diterima tidak dapat dipakai ulang meski token disimpan.
- **Status:** `todo`
- **Requirements:** INV-004/008/009/010, AC-INV-02/05/06

### T-408 — Daftar & revoke undangan (Super Admin)

- **Deskripsi:** Sediakan tampilan minimal daftar undangan (email, status, expiry) dan aksi revoke.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-403
- **Acceptance Criteria:**
  - [ ] Hanya `super_admin` yang dapat mengakses (server + RLS).
  - [ ] Status undangan terlihat: aktif, diterima, di-revoke, kedaluwarsa.
  - [ ] Revoke mengisi `revoked_at` dan langsung membuat token tidak valid.
  - [ ] Aksi revoke tercatat di audit log.
  - [ ] Business tidak dapat membaca tabel undangan.
- **Status:** `todo`
- **Requirements:** INV-005, ACC-*, AC-SEC-03

---

## Phase 5 — Business Verification

**Tujuan:** alur review manual Super Admin + status page lengkap.

### T-501 — Migration tabel `business_verifications`

- **Deskripsi:** Buat tabel riwayat verifikasi sesuai PRD §13.4, termasuk constraint alasan penolakan, constraint field review, dan partial unique index satu `pending` per bisnis.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-301
- **Acceptance Criteria:**
  - [ ] Tabel sesuai PRD §13.4.
  - [ ] `rejection_reason` wajib saat `status='rejected'`.
  - [ ] `reviewed_by` & `reviewed_at` wajib untuk status final.
  - [ ] Partial unique index satu `pending` per bisnis ada.
  - [ ] Index `(business_id, created_at desc)` ada.
- **Status:** `todo`
- **Requirements:** DB §13.4, VER-009

### T-502 — Server action pengajuan verifikasi

- **Deskripsi:** Izinkan Business mengajukan verifikasi yang membuat baris `business_verifications` `pending`. Tidak ada upload file; `evidence_url` opsional hanya sebagai referensi URL.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-501
- **Acceptance Criteria:**
  - [ ] Hanya pemilik bisnis yang dapat mengajukan untuk bisnisnya.
  - [ ] Bisnis harus punya data wajib lengkap.
  - [ ] Tidak dapat membuat dua pengajuan `pending` sekaligus.
  - [ ] Audit log `verification.submitted` ditulis.
  - [ ] `verification_status` bisnis tetap/berubah ke `pending`.
- **Status:** `todo`
- **Requirements:** VER-001/003, EC-19

### T-503 — Daftar pengajuan bisnis (Super Admin)

- **Deskripsi:** Buat `/admin/businesses`: tabel pengajuan dengan filter status dan tautan ke detail.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-501, T-106
- **Acceptance Criteria:**
  - [ ] Hanya `super_admin` yang dapat mengakses.
  - [ ] Filter status berfungsi (pending/verified/rejected/suspended).
  - [ ] Kolom: nama bisnis, owner, email, status, tanggal pengajuan.
  - [ ] Pagination atau batas jumlah baris diterapkan.
  - [ ] Tidak ada fitur dashboard tambahan.
- **Status:** `todo`
- **Requirements:** VER-004, ACC-007

### T-504 — Halaman detail pengajuan (Super Admin)

- **Deskripsi:** Tampilkan detail bisnis + kontak + bukti + riwayat keputusan, dengan aksi Approve/Reject/Suspend/Restore.
- **Prioritas:** P1
- **Estimasi:** L
- **Dependencies:** T-503
- **Acceptance Criteria:**
  - [ ] Semua field verifikasi tampil.
  - [ ] Riwayat keputusan tampil berurutan.
  - [ ] Aksi sesuai status tersedia (tidak menampilkan aksi yang tidak valid).
  - [ ] Link Google Maps/Review dapat dibuka dan sudah tervalidasi domain.
  - [ ] Akses non-super_admin → 403.
- **Status:** `todo`
- **Requirements:** VER-003/010, UI §10.5

### T-505 — Server action approve

- **Deskripsi:** Implementasikan approve: cek role → transisi atomik `pending → verified` → isi `verified_at` → catat riwayat → audit.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-504
- **Acceptance Criteria:**
  - [ ] Hanya `super_admin`.
  - [ ] Bisnis berstatus `pending` berubah ke `verified` + `verified_at` terisi.
  - [ ] Baris `business_verifications` diperbarui/ditambah dengan `reviewed_by`, `reviewed_at`.
  - [ ] Aksi pada status yang salah ditolak dengan pesan jelas.
  - [ ] Audit log `verification.approved` ditulis.
  - [ ] Business mendapat akses pada request berikutnya.
- **Status:** `todo`
- **Requirements:** VER-005/009, AC-VER-02

### T-506 — Server action reject

- **Deskripsi:** Implementasikan reject dengan alasan wajib (10–1000 karakter).
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-504
- **Acceptance Criteria:**
  - [ ] Alasan wajib; kosong/terlalu pendek ditolak validasi server.
  - [ ] Status menjadi `rejected`; `reviewed_by`, `reviewed_at`, `rejection_reason` terisi.
  - [ ] Alasan terlihat oleh Business pemilik.
  - [ ] Audit log `verification.rejected` ditulis (alasan boleh masuk metadata).
  - [ ] Business kehilangan akses fitur utama.
- **Status:** `todo`
- **Requirements:** VER-006/009, AC-VER-03

### T-507 — Server action suspend & restore

- **Deskripsi:** Implementasikan suspend (`verified → suspended`) dan restore (`suspended → pending`, wajib verifikasi ulang).
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-504
- **Acceptance Criteria:**
  - [ ] Suspensi mencabut akses pada request berikutnya.
  - [ ] Restore mengubah status ke `pending` dan mengisi riwayat; bisnis harus di-approve ulang.
  - [ ] Data bisnis tidak dihapus saat suspend.
  - [ ] Audit log `verification.suspended` / `verification.restored` ditulis.
  - [ ] Transisi tidak valid ditolak.
- **Status:** `todo`
- **Requirements:** VER-007/008/009, ACC-006

### T-508 — Riwayat keputusan verifikasi

- **Deskripsi:** Tampilkan riwayat verifikasi per bisnis untuk Super Admin (aktor, waktu, status, alasan).
- **Prioritas:** P2
- **Estimasi:** S
- **Dependencies:** T-501, T-504
- **Acceptance Criteria:**
  - [ ] Riwayat berurutan terbaru → terlama.
  - [ ] Nama aktor ditampilkan (bukan hanya UUID).
  - [ ] Hanya `super_admin` dapat melihat.
  - [ ] Tidak dapat diubah/dihapus dari UI.
- **Status:** `todo`
- **Requirements:** VER-010, AUD-004

### T-509 — Halaman status verifikasi final (empat status)

- **Deskripsi:** Selesaikan `/business/verification-status` agar menangani semua status, termasuk ajukan ulang setelah ditolak dan tampilan suspend.
- **Prioritas:** P1
- **Estimasi:** M
- **Dependencies:** T-307, T-505, T-506, T-507
- **Acceptance Criteria:**
  - [ ] Empat status tampil akurat sesuai data.
  - [ ] Aksi yang tersedia konsisten dengan status.
  - [ ] Tidak ada kebocoran data bisnis lain.
  - [ ] Business tidak dapat mengubah status dari UI maupun request.
  - [ ] Setelah approve, refresh halaman menampilkan status verified.
- **Status:** `todo`
- **Requirements:** ACC-003/004/005/006, AC-VER-01..06

---

## Phase 6 — Authorization & Security

**Tujuan:** proteksi berlapis: route guard, RLS, rate limit, audit.

### T-601 — Proxy (redirect UX) + guard server

- **Deskripsi:** Tambahkan `src/proxy.ts` (konvensi Next.js 16, sebelumnya `middleware`) untuk redirect cepat berdasarkan keberadaan sesi, dan pastikan setiap route terlindungi memanggil guard server.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-106, T-205
- **Acceptance Criteria:**
  - [ ] Tanpa sesi → `/auth?next=...`.
  - [ ] `super_admin` → `/admin/*`; `business` verified → `/business/*`.
  - [ ] Middleware **tidak** menjadi satu-satunya kontrol; guard server ada di setiap halaman terlindungi.
  - [ ] Guard server tetap menolak bila middleware dilewati (diuji).
  - [ ] Tidak ada redirect loop.
- **Status:** `todo`
- **Requirements:** ROUTE-* , SEC-012, AC-SEC-08

### T-602 — RLS `profiles`

- **Deskripsi:** Aktifkan RLS + policy: user baca/ubah profil sendiri (kolom terbatas), Super Admin akses penuh; cabut hak update kolom `role` & `account_status`.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-106
- **Acceptance Criteria:**
  - [ ] User hanya dapat membaca baris profilnya sendiri.
  - [ ] User dapat mengubah `full_name`/`phone`, tidak dapat mengubah `role`/`account_status`.
  - [ ] `authenticated` tidak punya `UPDATE` pada kolom `role`.
  - [ ] Super Admin dapat membaca semua profil.
  - [ ] Test dengan user nyata membuktikan policy (bukan service role).
- **Status:** `todo`
- **Requirements:** SEC-002/005/006, AC-SEC-02

### T-603 — RLS `businesses`

- **Deskripsi:** Policy: Business baca/ubah bisnis sendiri (kolom terbatas), Super Admin penuh; kolom status tidak dapat diubah Business.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-301
- **Acceptance Criteria:**
  - [ ] Business hanya melihat barisnya sendiri.
  - [ ] Business tidak dapat mengubah `verification_status`, `verified_at`, `owner_id`.
  - [ ] Super Admin dapat membaca semua bisnis.
  - [ ] Query lintas bisnis mengembalikan kosong, bukan error yang membocorkan.
  - [ ] Test RLS dengan dua Business berbeda.
- **Status:** `todo`
- **Requirements:** SEC-006, ACC-009, AC-SEC-01/06

### T-604 — RLS `business_verifications`, `business_invitations`, `audit_logs`

- **Deskripsi:** Policy per tabel: riwayat verifikasi (owner read, insert pengajuan sendiri, super admin penuh), undangan (super admin saja), audit log (super admin read, insert service role).
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-501, T-401
- **Acceptance Criteria:**
  - [ ] Business hanya membaca riwayat verifikasi bisnisnya.
  - [ ] Business dapat insert pengajuan untuk bisnisnya sendiri.
  - [ ] Business **tidak** dapat membaca/menulis `business_invitations`.
  - [ ] Business **tidak** dapat membaca `audit_logs`.
  - [ ] Tidak ada policy `update`/`delete` pada `audit_logs`.
  - [ ] Test dengan user nyata.
- **Status:** `todo`
- **Requirements:** SEC-005/011, AC-SEC-03/07

### T-605 — Rate limiting endpoint autentikasi

- **Deskripsi:** Terapkan rate limit pada login, forgot password, registrasi, kirim ulang verifikasi, dan accept-invitation menggunakan tabel Postgres `auth_rate_limits` (Q-07).
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-204, T-208, T-304
- **Acceptance Criteria:**
  - [ ] Setiap endpoint memiliki batas yang terdokumentasi (mis. per email + per IP).
  - [ ] Melebihi batas → 429 + pesan standar (EC-22).
  - [ ] Rate limit tidak bisa dilewati dengan mengubah header sederhana.
  - [ ] Respons 429 tidak membocorkan keberadaan akun.
  - [ ] Ada test untuk kondisi di bawah & di atas batas.
  - [ ] Counter disimpan di tabel `auth_rate_limits`; tidak ada dependency Redis.
- **Status:** `todo`
- **Requirements:** SEC-008, AUTH-R11, AC-SEC-06

### T-606 — Layanan audit log

- **Deskripsi:** Buat modul server tunggal untuk menulis audit log (actor, action, target, metadata, ip, user agent) dengan sanitasi agar tidak ada secret.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-104
- **Acceptance Criteria:**
  - [ ] Satu fungsi `writeAuditLog()` dipakai seluruh fitur.
  - [ ] Metadata tidak pernah memuat password, token plaintext, atau service key (ada guard/sanitizer).
  - [ ] Kegagalan audit tidak membocorkan detail ke client (di-log di server).
  - [ ] Daftar nama action terdokumentasi (namespace `auth.*`, `business.*`, `invitation.*`, `verification.*`, `security.*`).
  - [ ] Unit test untuk sanitasi.
- **Status:** `todo`
- **Requirements:** AUD-001..005, SEC-011/016

### T-607 — Hardening: role immutability & proteksi tambahan

- **Deskripsi:** Tambahkan trigger/constraint yang menolak perubahan `role`, `account_status`, `verification_status` dari peran non-sistem; pastikan tidak ada jalur update lain. Terapkan header keamanan dasar.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-602, T-603
- **Acceptance Criteria:**
  - [ ] Perubahan `profiles.role` di luar proses tervalidasi ditolak di level DB.
  - [ ] Percobaan eskalasi role tercatat sebagai `security.role_escalation_attempt` (bila terdeteksi di server).
  - [ ] `security definer` function memakai `search_path` eksplisit.
  - [ ] Header keamanan dasar diterapkan.
  - [ ] Tidak ada route debug/admin tersembunyi.
- **Status:** `todo`
- **Requirements:** SEC-001/002/020, EC-14

### T-608 — Verifikasi tidak ada secret di bundle client

- **Deskripsi:** Periksa hasil build untuk memastikan service role key dan variabel rahasia tidak masuk bundle client.
- **Prioritas:** P0
- **Estimasi:** S
- **Dependencies:** T-102, T-605
- **Acceptance Criteria:**
  - [ ] Pencarian string secret pada output build tidak menemukan hasil.
  - [ ] Tidak ada `NEXT_PUBLIC_*` yang berisi nilai rahasia.
  - [ ] Hasil pemeriksaan didokumentasikan.
  - [ ] Pemeriksaan dapat diulang (script/command tercatat).
- **Status:** `todo`
- **Requirements:** SEC-003, AC-SEC-04

---

## Phase 7 — Testing & Validation

**Tujuan:** membuktikan seluruh alur dan aturan keamanan bekerja.

> Gunakan **Vitest** untuk unit & integration test dan **Playwright** untuk E2E (Q-12).

### T-701 — Unit test validasi & util

- **Deskripsi:** Uji skema validasi (login, registrasi, undangan, verifikasi), pemetaan error, helper role/status, dan util token menggunakan **Vitest**.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** Phase 2–5
- **Acceptance Criteria:**
  - [ ] Setiap skema punya test valid & invalid.
  - [ ] Pemetaan error diuji untuk kode Supabase yang ditangani.
  - [ ] Util token diuji (format, hash, entropi).
  - [ ] Cakupan branch ≥ 80% untuk modul tersebut.
- **Status:** `todo`
- **Requirements:** AGENTS §13.1

### T-702 — Integration test alur registrasi & verifikasi email

- **Deskripsi:** Uji alur register → kirim verifikasi → verifikasi email → status pending (E2E **Playwright** untuk alur browser + assertion data).
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-304, T-306
- **Acceptance Criteria:**
  - [ ] Test membuktikan user, profil, dan bisnis terbentuk dengan status benar.
  - [ ] Test membuktikan akses ditolak sebelum email terverifikasi.
  - [ ] Test membuktikan role tidak dapat diubah lewat input.
  - [ ] Test berjalan di environment terisolasi (bukan database produksi).
- **Status:** `todo`
- **Requirements:** AC-REG-01..05

### T-703 — Integration test login, logout, reset password

- **Deskripsi:** Uji login sukses/gagal, remember me, logout, forgot & reset password (E2E **Playwright** + integration **Vitest**).
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-204..T-209
- **Acceptance Criteria:**
  - [ ] Redirect per role/status sesuai PRD §10.8.
  - [ ] Login gagal tidak membedakan email ada/tidak.
  - [ ] After logout, route terlindungi tidak dapat diakses.
  - [ ] Reset dengan token valid berhasil; token kedaluwarsa ditolak.
  - [ ] Remember me menghasilkan persistensi cookie yang benar.
- **Status:** `todo`
- **Requirements:** AC-AUTH-01..08

### T-704 — Test matriks akses role

- **Deskripsi:** Uji matriks `AGENTS.md` §6.3 untuk anonim, business pending/verified/rejected/suspended, dan super_admin.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-601
- **Acceptance Criteria:**
  - [ ] Setiap sel matriks memiliki assertion.
  - [ ] `business` → `/admin/*` = 403.
  - [ ] `super_admin` → `/business/*` = 403.
  - [ ] Status non-verified diarahkan ke status page.
  - [ ] Test tidak memakai service role untuk mensimulasikan user.
- **Status:** `todo`
- **Requirements:** ACC-*, AC-SEC-05/08

### T-705 — Test RLS

- **Deskripsi:** Uji isolasi data antar Business dan proteksi kolom sensitif.
- **Prioritas:** P0
- **Estimasi:** L
- **Dependencies:** T-602, T-603, T-604
- **Acceptance Criteria:**
  - [ ] Business A tidak dapat SELECT/UPDATE data Business B.
  - [ ] Business tidak dapat UPDATE `profiles.role`.
  - [ ] Business tidak dapat UPDATE `businesses.verification_status`.
  - [ ] Business tidak dapat SELECT `business_invitations`.
  - [ ] Business tidak dapat SELECT `audit_logs`.
  - [ ] Test memakai anon/authenticated key dengan user nyata.
- **Status:** `todo`
- **Requirements:** AC-SEC-01/02/03

### T-706 — Test undangan

- **Deskripsi:** Uji undangan valid, kedaluwarsa, sudah dipakai, di-revoke, dan email mismatch.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-407
- **Acceptance Criteria:**
  - [ ] Kelima skenario memiliki test.
  - [ ] Test membuktikan token tidak dapat dipakai dua kali.
  - [ ] Test membuktikan token plaintext tidak tersimpan (cek DB).
  - [ ] Test membuktikan email tidak dapat diganti.
- **Status:** `todo`
- **Requirements:** AC-INV-01..06

### T-707 — Test verifikasi bisnis

- **Deskripsi:** Uji approve, reject (+alasan wajib), suspend, restore, dan pencatatan riwayat.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-505..T-508
- **Acceptance Criteria:**
  - [ ] Approve mengubah status & memberi akses.
  - [ ] Reject tanpa alasan gagal; dengan alasan tersimpan.
  - [ ] Suspend mencabut akses.
  - [ ] Restore mengubah status ke `pending`; akses tetap dicabut sampai di-approve ulang.
  - [ ] Riwayat & audit log bertambah sesuai aksi.
  - [ ] Business tidak dapat mengubah statusnya sendiri.
- **Status:** `todo`
- **Requirements:** AC-VER-01..06

### T-708 — Security review & checklist

- **Deskripsi:** Jalankan checklist keamanan akhir: enumerasi, rate limit, secret, header, error leakage, audit completeness, scope compliance.
- **Prioritas:** P0
- **Estimasi:** M
- **Dependencies:** T-701..T-707
- **Acceptance Criteria:**
  - [ ] Semua SEC-001..SEC-020 diverifikasi dengan bukti (test/command/manual).
  - [ ] Tidak ada role selain `super_admin` dan `business` di codebase.
  - [ ] Tidak ada fitur di luar scope yang terimplementasi.
  - [ ] Tidak ada password/token plaintext di DB, log, atau bundle.
  - [ ] Laporan checklist ditulis dan diserahkan ke manusia.
- **Status:** `todo`
- **Requirements:** seluruh §14 PRD

---

## Dependency Graph (ringkas)

```
T-001 ─┬─ T-002 ─┐
       ├─ T-003 ─┼─ T-004 ─┬─ T-101 ─ T-102 ─ T-103 ─┐
       └─────────┘         │                          ├─ T-106 ─┬─ T-204 ─ T-205 ─ T-601
                           ├─ T-104 ─┬─ T-105 ─ T-107   │         ├─ T-207
                           │         ├─ T-301 ─┬─ T-302 ─ T-303 ─ T-304 ─ T-305
                           │         │         └─ T-501 ─┬─ T-502
                           │         │                   └─ T-503 ─ T-504 ─┬─ T-505 ─┐
                           │         └─ T-401 ─ T-402 ─ T-403 ─ T-404     ├─ T-506 ─┤
                           │                                 T-405 ─ T-406 ─ T-407     ├─ T-509
                           │                                 T-408                   └─ T-507
                           └─ T-606 ─ T-608
T-108 ─ T-109
T-108 ─ T-201 ─ T-202 ─ T-203
T-602 ─ T-603 ─ T-607
T-604
T-605
```

---

## Task dengan Keputusan Tertunda

**Tidak ada task yang diblokir keputusan produk saat ini.** Semua Q-01…Q-12 sudah dikonfirmasi (lihat `docs/PRD_AUTH.md` §19).

Sisa item terbuka bersifat operasional dan tidak memblokir coding:

| # | Item | Task terkait |
|---|---|---|
| O-01 | Package manager (rekomendasi: npm) | Phase 0 |
| O-02 | Deployment target | Tidak memblokir |
| O-03 | Domain pengirim & verifikasi domain Resend | T-404 |
| O-04 | URL final halaman T&C/Privacy | T-303 |

Task tidak boleh dimulai sebelum Phase 0 (T-004) disetujui.

# PRD — Authentication & Business Verification

**Platform:** QR & NFC Google Review Management
**Versi:** 1.0 (Draft)
**Tanggal:** 2026-12-08
**Status:** Menunggu persetujuan — belum ada implementasi kode
**Dokumen terkait:** `AGENTS.md`, `docs/TASKS_AUTH.md`

---

## Legenda

| Label | Arti |
|---|---|
| **[FINAL]** | Keputusan produk yang sudah disepakati; tidak boleh diubah tanpa persetujuan. |
| **[REKOMENDASI]** | Usulan teknis dari arsitek; boleh diubah dengan alasan. |
| **[PERLU KONFIRMASI]** | Belum diputuskan; jangan diasumsikan saat implementasi. |

ID requirement: `AUTH-*`, `REG-*`, `INV-*`, `VER-*`, `ACC-*`, `SEC-*`, `UI-*`, `ROUTE-*`, `DB-*`, `NFR-*`.

---

## 1. Product Overview

Platform ini adalah SaaS untuk mengelola perangkat **QR Code** dan **NFC** yang mengarahkan pelanggan langsung ke **halaman Google Review** sebuah toko. Pemilik toko memasang perangkat fisik; pelanggan memindai/mengetuk dan langsung dibawa ke formulir ulasan Google.

Modul yang dibangun pada fase ini adalah **Authentication & Business Verification**: pintu masuk seluruh platform. Tanpa modul ini, tidak ada Business yang bisa diverifikasi dan tidak ada data yang bisa dilindungi.

Prinsip inti:

1. Hanya ada **dua role**: `super_admin` dan `business`.
2. Setiap Business **wajib diverifikasi manual** sebelum mendapat akses.
3. Identitas dikelola **Supabase Auth**; otorisasi data dijaga **RLS + guard server**.
4. Pendaftaran bersifat **hybrid**: mandiri (self registration) atau melalui undangan Super Admin.

---

## 2. Problem Statement

**Untuk Business:** proses onboarding harus jelas, aman, dan tidak membingungkan. Pemilik toko perlu tahu di tahap mana ia berada (verifikasi email → pengajuan → menunggu review → disetujui/ditolak) tanpa harus menghubungi admin.

**Untuk Super Admin:** perlu cara terkontrol untuk menerima bisnis yang sah dan menolak/menangguhkan yang tidak sah, dengan jejak audit yang bisa dipertanggungjawabkan.

**Untuk platform:** perlu mencegah akses tidak sah ke data bisnis, mencegah eskalasi role, dan mencegah penyalahgunaan endpoint autentikasi — tanpa menambah kompleksitas fitur di luar autentikasi.

Masalah yang harus dihindari:

- Akun Business bisa mengakses data bisnis lain.
- Role bisa dimanipulasi dari client.
- Bisnis yang belum diverifikasi tetap bisa memakai platform.
- Undangan bisa dipakai berulang atau oleh email lain.
- Tidak ada jejak siapa menyetujui/menolak apa dan kapan.

---

## 3. Goals

| ID | Goal | Ukuran keberhasilan |
|---|---|---|
| G-01 | Business dapat mendaftar dan menyelesaikan onboarding secara mandiri | Pengguna menyelesaikan registrasi → verifikasi email → pengajuan tanpa bantuan admin |
| G-02 | Super Admin dapat memverifikasi bisnis secara manual dan terdokumentasi | Setiap keputusan punya aktor, waktu, dan alasan (jika ditolak) |
| G-03 | Akses data terisolasi per bisnis | Business A tidak dapat membaca/mengubah data Business B (dibuktikan test RLS) |
| G-04 | Role dan status tidak dapat dimanipulasi dari client | Role hanya dari server/DB; perubahan role tercatat di audit log |
| G-05 | Alur auth bebas kebocoran informasi | Login & forgot password tidak mengungkap keberadaan akun |
| G-06 | Sesi aman dan dapat dikelola | Logout server-side; remember me berfungsi; sesi tidak dapat dipalsukan |

---

## 4. Non-Goals

Secara eksplisit **tidak** dibangun pada fase ini:

- Super Admin Dashboard lengkap.
- Business Dashboard lengkap.
- QR Code Generator, NFC Management, Device Management, Redirect Management.
- Google Review Analytics.
- Subscription, paket berlangganan, payment gateway.
- Customer Page.
- Multi-role (Manager, Staff, Admin Cabang).
- Social login (Google, Facebook).
- Notifikasi in-app, chat, atau ticketing.
- Mobile app.

Jika kebutuhan muncul, catat di §18 tanpa spesifikasi.

---

## 5. User Roles

### 5.1 `super_admin` **[FINAL]**

- Mengelola seluruh platform.
- Tidak dapat mendaftar melalui registrasi publik.
- Akun awal dibuat melalui **bootstrap aman** (script server-side / SQL manual oleh operator).
- Dapat mengundang Business, memverifikasi, menolak, menangguhkan, dan memulihkan bisnis.
- Dapat melihat audit log.
- Pembuatan Super Admin tambahan: **ditunda** (Q-09). Fase ini hanya menyediakan bootstrap satu Super Admin; mekanisme undangan admin belum dirancang dan tidak diimplementasikan. Jika nanti dibutuhkan, role tetap `super_admin` (tanpa role baru) dan wajib mekanisme server-side terdokumentasi + audited.

### 5.2 `business` **[FINAL]**

- Pemilik/penanggung jawab bisnis.
- Dapat mendaftar mandiri atau menerima undangan.
- Hanya mengakses data bisnisnya sendiri.
- Tidak dapat mengubah role-nya sendiri.
- Tidak dapat mengakses area admin.

### 5.3 Aturan Role **[FINAL]**

- Hanya dua nilai enum. Tidak ada role ketiga.
- Role ditentukan **server-side**, divalidasi ulang pada setiap akses.
- Role tidak boleh berasal dari `user_metadata`, body request, query param, atau state client.
- Perubahan role hanya melalui proses server terdokumentasi + audit log.

---

## 6. User Stories

### Business

| ID | Sebagai | Saya ingin | Agar |
|---|---|---|---|
| US-01 | calon Business | mendaftar dengan email & password serta data bisnis | dapat mengajukan akun |
| US-02 | calon Business | menerima dan membuka tautan verifikasi email | akun saya aktif |
| US-03 | calon Business | melihat status pengajuan (pending/verified/rejected/suspended) | tahu langkah berikutnya |
| US-04 | calon Business | membaca alasan penolakan | dapat memperbaiki pengajuan |
| US-05 | Business | login dengan email & password | masuk ke area bisnis |
| US-06 | Business | memilih "remember me" | tidak perlu login ulang di perangkat sendiri |
| US-07 | Business | logout | mengakhiri sesi dengan aman |
| US-08 | Business | mereset password via email | memulihkan akses saat lupa password |
| US-09 | calon Business | menerima undangan dari Super Admin | bergabung tanpa mengisi seluruh form dari awal |

### Super Admin

| ID | Sebagai | Saya ingin | Agar |
|---|---|---|---|
| US-10 | Super Admin | mengundang pemilik bisnis via email | onboarding terkontrol |
| US-11 | Super Admin | melihat daftar pengajuan bisnis | dapat memeriksa satu per satu |
| US-12 | Super Admin | menyetujui atau menolak pengajuan dengan alasan | keputusan jelas dan tercatat |
| US-13 | Super Admin | menangguhkan bisnis bermasalah | mencabut akses tanpa menghapus data |
| US-14 | Super Admin | melihat riwayat keputusan verifikasi | audit dan pertanggungjawaban |
| US-15 | Super Admin | membatalkan undangan yang belum dipakai | mencegah penyalahgunaan |

### Platform / Keamanan

| ID | Sebagai | Saya ingin | Agar |
|---|---|---|---|
| US-16 | sistem | menolak akses tanpa sesi valid | data terlindungi |
| US-17 | sistem | menolak Business mengakses data bisnis lain | isolasi data terjaga |
| US-18 | sistem | mencatat aksi sensitif | investigasi insiden mungkin |

---

## 7. Functional Requirements

### 7.1 Authentication

| ID | Requirement | Label |
|---|---|---|
| AUTH-001 | Login menggunakan email + password melalui Supabase Auth. | FINAL |
| AUTH-002 | Email wajib terverifikasi sebelum Business dapat menyelesaikan aktivasi. | FINAL |
| AUTH-003 | Tersedia logout yang menghapus sesi di server dan client. | FINAL |
| AUTH-004 | Tersedia "remember me" yang mengatur persistensi sesi. | FINAL |
| AUTH-005 | Tersedia forgot password yang mengirim tautan reset. | FINAL |
| AUTH-006 | Tersedia reset password yang memvalidasi token recovery di server sebelum mengizinkan perubahan password. | FINAL |
| AUTH-007 | Password tidak disimpan di tabel `profiles` atau tabel aplikasi lain. | FINAL |
| AUTH-008 | Sesi divalidasi di server pada setiap request ke area terlindungi. | FINAL |
| AUTH-009 | Login dengan kredensial benar tetapi email belum terverifikasi menampilkan opsi kirim ulang verifikasi (bukan pesan "email tidak terdaftar"). | FINAL |
| AUTH-010 | Setelah login berhasil, redirect ditentukan oleh role + status verifikasi (lihat ROUTE-003). | FINAL |
| AUTH-011 | Akun dengan `account_status = 'disabled'` ditolak di server meskipun kredensial valid. | FINAL |

### 7.2 Registration (Self)

| ID | Requirement | Label |
|---|---|---|
| REG-001 | Form registrasi memisahkan **informasi akun** dan **informasi bisnis**. | FINAL |
| REG-002 | Data akun: nama lengkap, email, nomor HP, password. | FINAL |
| REG-003 | Data bisnis: nama bisnis, alamat, link Google Maps, link Google Review. | FINAL |
| REG-004 | Registrasi membuat user Supabase Auth, baris `profiles`, dan baris `businesses` dengan `verification_status = 'pending'`. | FINAL |
| REG-005 | Role akun baru selalu `business`; tidak dapat dipilih pengguna. | FINAL |
| REG-006 | Setelah registrasi, sistem mengirim email verifikasi. | FINAL |
| REG-007 | Business yang belum verifikasi email tidak dapat menyelesaikan aktivasi dan tidak dapat mengakses fitur utama. | FINAL |
| REG-008 | Setelah email terverifikasi, pengajuan berstatus `pending` dan menunggu review Super Admin. | FINAL |
| REG-009 | Registrasi dengan email yang sudah terdaftar tidak mengungkap status akun secara eksplisit; UI menampilkan pesan netral + saran cek email. | FINAL |
| REG-010 | Registrasi tunduk pada rate limiting (SEC-008). | FINAL |
| REG-011 | Satu akun Business memiliki tepat satu bisnis. | FINAL (Q-01) |
| REG-012 | Registrasi mensyaratkan persetujuan Syarat & Ketentuan / Kebijakan Privasi; divalidasi di server, bukan hanya checkbox UI. | FINAL (Q-10) |

### 7.3 Invitation

| ID | Requirement | Label |
|---|---|---|
| INV-001 | Super Admin dapat membuat undangan dengan memasukkan email calon Business. | FINAL |
| INV-002 | Undangan memiliki token acak berentropi tinggi (≥ 32 byte) dan disimpan sebagai **hash** di database. | FINAL |
| INV-003 | Undangan memiliki masa berlaku (`expires_at`). | FINAL |
| INV-004 | Undangan hanya dapat diterima satu kali (`accepted_at` diisi saat berhasil). | FINAL |
| INV-005 | Undangan dapat dibatalkan Super Admin (`revoked_at`); token langsung tidak valid. | FINAL |
| INV-006 | Undangan kedaluwarsa tidak dapat digunakan. | FINAL |
| INV-007 | Email penerima harus **sama** dengan email undangan (case-insensitive); pengguna tidak dapat mengganti email undangan. | FINAL |
| INV-008 | Penerima membuat password dan melengkapi profil saat menerima undangan. | FINAL |
| INV-009 | Jika data bisnis belum ada, penerima melengkapi informasi bisnis saat penerimaan. | FINAL |
| INV-010 | Setelah penerimaan, bisnis tetap harus melewati verifikasi Super Admin sebelum mendapat akses. | FINAL |
| INV-011 | Token undangan divalidasi sepenuhnya di server; token plaintext tidak pernah disimpan atau di-log. | FINAL |
| INV-012 | Maksimal satu undangan aktif per email; membuat undangan baru me-revoke undangan aktif sebelumnya. | REKOMENDASI |
| INV-013 | Pengiriman email (verifikasi, undangan, reset password) memakai **Resend**, baik via SMTP Resend di Supabase maupun Resend API dari server. | FINAL (Q-05) |

### 7.4 Business Verification

| ID | Requirement | Label |
|---|---|---|
| VER-001 | Setiap bisnis wajib melewati verifikasi manual Super Admin. | FINAL |
| VER-002 | Status verifikasi: `pending`, `verified`, `rejected`, `suspended`. | FINAL |
| VER-003 | Data yang dapat diperiksa: nama bisnis, alamat, link Google Maps, link Google Review, nomor kontak, bukti tambahan (opsional). | FINAL |
| VER-004 | Super Admin dapat melihat daftar dan detail pengajuan. | FINAL |
| VER-005 | Super Admin dapat menyetujui pengajuan → status `verified`, `verified_at` diisi. | FINAL |
| VER-006 | Super Admin dapat menolak pengajuan dengan alasan wajib → status `rejected`. | FINAL |
| VER-007 | Super Admin dapat menangguhkan bisnis → status `suspended`. | FINAL |
| VER-008 | Super Admin dapat memulihkan bisnis tersuspensi ke status `pending`; bisnis harus diverifikasi ulang. | FINAL (Q-03) |
| VER-009 | Setiap keputusan verifikasi dicatat di `business_verifications` (aktor, waktu, status, alasan) dan `audit_logs`. | FINAL |
| VER-010 | Riwayat keputusan dapat dilihat Super Admin. | FINAL |
| VER-011 | Google Maps & Google Review hanya referensi keberadaan bisnis, bukan bukti kepemilikan. | FINAL |
| VER-012 | Sistem tidak pernah meminta password akun Google pengguna. | FINAL |
| VER-013 | Bisnis berstatus `pending`/`rejected`/`suspended` tidak dapat mengakses fitur utama. | FINAL |
| VER-014 | Business dapat mengajukan ulang setelah penolakan; status kembali ke `pending` dengan entri verifikasi baru. | FINAL (Q-02) |
| VER-015 | Perubahan data bisnis setelah `verified` tidak memicu review ulang; perubahan dicatat di `audit_logs`. | FINAL (Q-04) |

### 7.5 Account Access Rules

| ID | Requirement | Label |
|---|---|---|
| ACC-001 | Pengguna belum login tidak dapat mengakses halaman terlindungi. | FINAL |
| ACC-002 | Business belum verifikasi email tidak dapat menyelesaikan aktivasi. | FINAL |
| ACC-003 | Business `pending` tidak dapat mengakses fitur utama. | FINAL |
| ACC-004 | Business `verified` dapat mengakses `/business/*`. | FINAL |
| ACC-005 | Business `rejected` tidak dapat menggunakan fitur utama. | FINAL |
| ACC-006 | Business `suspended` kehilangan akses sampai status dipulihkan. | FINAL |
| ACC-007 | Super Admin dapat mengakses `/admin/*` sesuai otorisasi. | FINAL |
| ACC-008 | Role yang tidak sesuai menerima 403, bukan redirect diam-diam. | FINAL |
| ACC-009 | Status akun dan status verifikasi bisnis disimpan terpisah. | FINAL |

### 7.6 Audit Log

| ID | Requirement | Label |
|---|---|---|
| AUD-001 | Dicatat: login sukses, login gagal, logout, permintaan reset password, reset password berhasil, registrasi, verifikasi email. | FINAL |
| AUD-002 | Dicatat: pembuatan undangan, penerimaan undangan, pembatalan undangan, undangan kedaluwarsa dipakai. | FINAL |
| AUD-003 | Dicatat: approve, reject (+alasan), suspend, restore. | FINAL |
| AUD-004 | Audit log bersifat append-only; tidak dapat diubah/dihapus oleh pengguna aplikasi. | FINAL |
| AUD-005 | Metadata audit tidak boleh memuat password, token plaintext, atau service key. | FINAL |

---

## 8. Non-Functional Requirements

| ID | Requirement | Target / Catatan |
|---|---|---|
| NFR-001 | Responsif | Berfungsi di mobile (≥ 360px), tablet, desktop |
| NFR-002 | Tema | Light, Dark, System; preferensi tersimpan |
| NFR-003 | Aksesibilitas | Label terhubung, fokus terlihat, kontras AA, navigasi keyboard |
| NFR-004 | Performa | Halaman auth LCP < 2.5s pada koneksi 4G |
| NFR-005 | Bahasa | UI Bahasa Indonesia; istilah teknis boleh Inggris |
| NFR-006 | Observability | Error server ter-log dengan korelasi `error_id` |
| NFR-007 | Kompatibilitas | Browser modern 2 versi terakhir (Chrome, Firefox, Safari, Edge) |
| NFR-008 | Keamanan sesi | Cookie httpOnly + secure + sameSite; refresh di server |
| NFR-009 | Skalabilitas | Desain query memakai index; tidak ada full table scan pada alur auth |
| NFR-010 | Auditabilitas | Setiap keputusan verifikasi dapat dilacak ke aktor & waktu |

---

## 9. User Flow

### 9.1 Self Registration **[FINAL]**

```
1. Pengguna buka /auth → tab "Daftar"
2. Isi informasi akun + informasi bisnis
3. Submit
   ├─ validasi client (UX)
   ├─ validasi server (otoritatif)
   ├─ buat Supabase Auth user (email belum terverifikasi)
   ├─ buat profiles (role=business, account_status=active)
   ├─ buat businesses (verification_status=pending)
   ├─ audit: business.registered
   └─ kirim email verifikasi
4. Pengguna buka tautan verifikasi → /auth/callback
   ├─ token diverifikasi server
   ├─ email_confirmed_at terisi
   └─ audit: auth.email.verified
5. Pengguna diarahkan ke halaman status verifikasi
   └─ status: "Email terverifikasi — pengajuan menunggu review"
6. Super Admin memeriksa pengajuan
7. Keputusan:
   ├─ APPROVE → verification_status=verified, verified_at=now
   │            → Business dapat mengakses /business/*
   └─ REJECT  → verification_status=rejected + rejection_reason
                → Business melihat alasan, tidak dapat akses fitur utama
```

### 9.2 Invitation Flow **[FINAL]**

```
1. Super Admin membuat undangan (email calon Business)
   ├─ generate token acak (≥32 byte)
   ├─ simpan token_hash, expires_at, created_by
   ├─ audit: invitation.created
   └─ kirim email berisi tautan /auth/accept-invitation?token=...
2. Penerima membuka tautan
   ├─ server hash token → lookup
   ├─ validasi: ada? belum accepted? belum revoked? belum expired?
   ├─ jika belum login → arahkan login/daftar dengan email undangan terkunci
   └─ jika login dengan email berbeda → tolak (INV-007)
3. Penerima membuat password + melengkapi profil
4. Jika bisnis belum ada → isi informasi bisnis
5. Server:
   ├─ set password akun (Supabase Auth)
   ├─ buat/perbarui profiles (role=business)
   ├─ buat businesses (verification_status=pending)
   ├─ tandai accepted_at
   ├─ audit: invitation.accepted
   └─ arahkan ke halaman status verifikasi
6. Super Admin memverifikasi bisnis (sama seperti 9.1 langkah 6–7)
```

### 9.3 Login Flow **[FINAL]**

```
1. Buka /auth → tab "Masuk"
2. Isi email + password (+ remember me opsional)
3. Server memanggil Supabase Auth signInWithPassword
   ├─ gagal → pesan generik "Email atau password salah."
   └─ sukses:
       ├─ cek email_confirmed_at → belum? tampilkan opsi kirim ulang verifikasi
       ├─ cek profiles.account_status → disabled? tolak
       ├─ cek role:
       │   ├─ super_admin → /admin
       │   └─ business → cek verification_status:
       │        ├─ verified → /business
       │        └─ lainnya → /business/verification-status
       └─ audit: auth.login.success
```

### 9.4 Forgot / Reset Password **[FINAL]**

```
1. /auth/forgot-password → masukkan email
2. Server selalu menampilkan pesan netral (anti-enumeration)
3. Jika email terdaftar → kirim tautan recovery
4. Pengguna buka tautan → /auth/reset-password (token recovery)
5. Server memvalidasi token & sesi recovery
6. Pengguna memasukkan password baru + konfirmasi
7. Server update password via Supabase Auth
8. Sesi lain di perangkat lain **diputus**; sesi saat ini tetap aktif dan diarahkan ke `/auth` (Q-06)
9. Redirect ke /auth dengan pesan sukses
```

### 9.5 Logout **[FINAL]**

```
1. Aksi logout (server)
2. Hapus cookie sesi
3. audit: auth.logout
4. Redirect ke /auth
```

### 9.6 Suspension **[FINAL]**

```
1. Super Admin menangguhkan bisnis → verification_status=suspended
2. audit: business.suspended
3. Request berikutnya dari Business tersebut:
   ├─ guard server menolak akses fitur utama
   └─ diarahkan ke halaman status verifikasi (menampilkan status suspended)
4. Pemulihan (restore) → status kembali ke `pending` dan harus diverifikasi ulang (VER-008)
```

---

## 10. UI/UX Requirements

### 10.1 Prinsip Desain **[FINAL]**

- Centered card layout.
- Premium, clean, minimalist.
- Logo & nama platform: **placeholder**.
- Light / Dark / System mode.
- Responsif: desktop, tablet, mobile.
- Bahasa Indonesia.

### 10.2 Login Page (`/auth`, mode Masuk) **[FINAL]**

| Elemen | Keterangan |
|---|---|
| Logo placeholder | Area logo di atas kartu |
| Nama platform placeholder | Teks brand |
| Judul | "Welcome Back" |
| Deskripsi singkat | 1–2 baris |
| Input email | `type="email"`, autocomplete `email` |
| Input password | `type="password"`, autocomplete `current-password` |
| Show/hide password | Tombol ikon dengan `aria-label` |
| Remember me | Checkbox |
| Forgot password | Tautan ke `/auth/forgot-password` |
| Tombol Masuk | Primary action, state loading |
| Theme switcher | Light / Dark / System |
| Tab/mode | Beralih ke "Daftar" tanpa pindah route |

Persyaratan UI:

- `UI-001` Tampilkan error per-field dan error global.
- `UI-002` Tombol submit disabled saat loading; cegah double submit.
- `UI-003` Fokus otomatis ke field email.
- `UI-004` Enter pada field password men-submit form.
- `UI-005` Pesan error diumumkan via `aria-live`.
- `UI-006` Preferensi tema tidak menyebabkan flash tema salah (hindari FOUC).

### 10.3 Registration Page (`/auth`, mode Daftar) **[FINAL]**

- Konsisten dengan Login (satu route, dua mode).
- Dua bagian jelas: **Informasi Akun** dan **Informasi Bisnis**.
- `UI-010` Validasi inline per-field.
- `UI-011` Indikator kekuatan/ketentuan password.
- `UI-012` Setelah submit, tampilkan status: "Cek email untuk verifikasi".
- `UI-013` Checkbox persetujuan Syarat & Ketentuan / Kebijakan Privasi **wajib** dicentang sebelum submit. Tautan menuju halaman legal (boleh URL eksternal/placeholder sampai halaman legal tersedia).

### 10.4 Verification Status Page **[FINAL — bagian dari verifikasi]**

Route: `/business/verification-status` **[REKOMENDASI]**

Menampilkan:

- Status saat ini (`pending`, `verified`, `rejected`, `suspended`).
- Penjelasan singkat tiap status.
- Alasan penolakan (jika `rejected`).
- Tanggal keputusan terakhir (jika ada).
- Tombol "Kirim ulang verifikasi email" bila email belum terverifikasi.
- Tombol aksi lanjutan sesuai status (mis. ajukan ulang bila diizinkan).

**Batas:** halaman ini **bukan** dashboard. Tidak ada statistik, grafik, atau navigasi fitur bisnis.

### 10.5 Super Admin Review (minimal) **[FINAL — batas minimal]**

Diperlukan untuk menjalankan VER-004/005/006/007:

- Daftar pengajuan bisnis (filter status).
- Detail pengajuan: data bisnis + kontak + bukti.
- Aksi: Approve / Reject (dengan alasan) / Suspend / Restore.
- Riwayat keputusan per bisnis.

**Batas:** tabel + detail + aksi. Tidak ada analytics, manajemen user global, atau modul lain. Penempatan route: `/admin/businesses` dan `/admin/businesses/[id]` **[REKOMENDASI]**.

### 10.6 Invitation Page (`/auth/accept-invitation`) **[FINAL]**

- Menampilkan nama platform + email undangan (read-only).
- Jika belum login: opsi masuk/daftar dengan email terkunci.
- Form: password + konfirmasi + nama lengkap + nomor HP (+ data bisnis bila belum ada).
- State: token valid, kedaluwarsa, sudah dipakai, di-revoke, email mismatch.

### 10.7 Forgot & Reset Password **[FINAL]**

- `/auth/forgot-password`: input email, pesan netral setelah submit.
- `/auth/reset-password`: input password baru + konfirmasi; validasi sesi recovery; pesan sukses/tautan tidak valid.

### 10.8 Redirect Setelah Login **[FINAL]**

| Kondisi | Tujuan |
|---|---|
| `super_admin` | `/admin` |
| `business` + `verified` + email terverifikasi | `/business` |
| `business` + status lain | `/business/verification-status` |
| Email belum terverifikasi | Halaman status verifikasi (mode "verifikasi email") |
| `account_status = disabled` | Logout + pesan ke `/auth` |

---

## 11. Authentication Rules

| ID | Aturan |
|---|---|
| AUTH-R01 | Password minimal 8 karakter; rekomendasi 12. Tidak boleh sama dengan email. **[REKOMENDASI: 12]** |
| AUTH-R02 | Password hanya dikelola Supabase Auth; tidak pernah melewati log aplikasi. |
| AUTH-R03 | Email dinormalisasi (trim + lowercase) sebelum lookup/insert. |
| AUTH-R04 | Email harus terverifikasi sebelum aktivasi Business selesai. |
| AUTH-R05 | Sesi diverifikasi di server; jangan percaya `localStorage`/cookie non-httpOnly sebagai bukti login. |
| AUTH-R06 | Logout menghapus sesi server-side dan cookie. |
| AUTH-R07 | Remember me hanya memengaruhi persistensi cookie; tidak memperpanjang hak akses. |
| AUTH-R08 | Reset password memerlukan token recovery valid; tautan kedaluwarsa ditolak. |
| AUTH-R09 | Login gagal tidak boleh membedakan "email tidak ada" vs "password salah". |
| AUTH-R10 | Setelah reset password, semua sesi lain di perangkat lain **diputus**; sesi saat ini tetap aktif. |
| AUTH-R11 | Maksimal percobaan login per email+IP dibatasi (SEC-008). |
| AUTH-R12 | Tidak ada auto-login setelah registrasi sebelum email terverifikasi. |

---

## 12. Business Verification Rules

| ID | Aturan |
|---|---|
| VER-R01 | Verifikasi bersifat manual; tidak ada auto-approve. |
| VER-R02 | Hanya `super_admin` yang dapat mengubah status verifikasi. |
| VER-R03 | Transisi status yang diizinkan: `pending → verified`, `pending → rejected`, `verified → suspended`, `suspended → pending` (restore, wajib verifikasi ulang), `rejected → pending` (ajukan ulang). |
| VER-R04 | Penolakan wajib menyertakan alasan (10–1000 karakter). |
| VER-R05 | Approve mengisi `verified_at`; reject mengisi `reviewed_at` + `reviewed_by` + `rejection_reason`. |
| VER-R06 | Setiap transisi menghasilkan baris di `business_verifications` dan `audit_logs`. |
| VER-R07 | Google Maps/Review URL divalidasi format & domain; bukan bukti kepemilikan. |
| VER-R08 | Bukti tambahan **tidak** diimplementasikan pada fase ini (tidak ada upload file). Kolom `evidence_url` tetap ada sebagai referensi URL opsional untuk masa depan. |
| VER-R09 | Suspensi tidak menghapus data; hanya mencabut akses. |
| VER-R10 | Business tidak dapat mengubah `verification_status` sendiri (RLS + kolom tidak di-grant). |

---

## 13. Database Requirements

> Semua tabel di schema `public`. Semua tabel **wajib** RLS aktif.
> Ini rancangan awal; finalisasi dilakukan di Phase 1 setelah konfirmasi.

### 13.1 Enum

```sql
create type public.user_role as enum ('super_admin', 'business');
create type public.account_status as enum ('active', 'disabled');
create type public.verification_status as enum ('pending', 'verified', 'rejected', 'suspended');
```

### 13.2 `profiles`

| Kolom | Tipe | Constraint | Catatan |
|---|---|---|---|
| `id` | `uuid` | PK, FK → `auth.users(id)` on delete cascade | Sama dengan auth user id |
| `full_name` | `text` | not null, check length 2–120 | |
| `email` | `text` | not null | Duplikat terkontrol dari auth.users untuk query; unique index pada `lower(email)` |
| `phone` | `text` | null, check format E.164 | Normalisasi `+62` |
| `role` | `user_role` | not null default `'business'` | Tidak di-grant update ke `authenticated` |
| `account_status` | `account_status` | not null default `'active'` | Terpisah dari verifikasi bisnis |
| `created_at` | `timestamptz` | not null default `now()` | |
| `updated_at` | `timestamptz` | not null default `now()` | Trigger update |

**Catatan penting:**
- `email` diduplikasi karena `auth.users` tidak dapat di-join bebas dari client; nilainya disinkronkan via trigger `handle_new_user`. Sumber kebenaran tetap `auth.users`.
- **Tidak ada** kolom password.
- Unique index: `create unique index profiles_email_lower_idx on profiles (lower(email));`

### 13.3 `businesses`

| Kolom | Tipe | Constraint | Catatan |
|---|---|---|---|
| `id` | `uuid` | PK default `gen_random_uuid()` | |
| `owner_id` | `uuid` | not null, FK → `profiles(id)` on delete restrict | |
| `business_name` | `text` | not null, check 2–160 | |
| `address` | `text` | not null, check 10–500 | |
| `google_maps_url` | `text` | not null, check https + domain | Validasi ganda (DB + server) |
| `google_review_url` | `text` | not null, check https + domain | |
| `verification_status` | `verification_status` | not null default `'pending'` | |
| `verified_at` | `timestamptz` | null | Diisi saat approve |
| `created_at` | `timestamptz` | not null default `now()` | |
| `updated_at` | `timestamptz` | not null default `now()` | |

**Index & constraint:**
- `create unique index businesses_owner_id_key on businesses (owner_id);` — satu bisnis per owner (REG-011, final).
- `create index businesses_verification_status_idx on businesses (verification_status);`

### 13.4 `business_verifications`

Riwayat keputusan verifikasi (append-only per keputusan).

| Kolom | Tipe | Constraint | Catatan |
|---|---|---|---|
| `id` | `uuid` | PK default `gen_random_uuid()` | |
| `business_id` | `uuid` | not null, FK → `businesses(id)` on delete cascade | |
| `submitted_by` | `uuid` | not null, FK → `profiles(id)` on delete restrict | Business atau Super Admin |
| `evidence_url` | `text` | null | Opsional, URL |
| `status` | `verification_status` | not null default `'pending'` | Hasil review |
| `reviewed_by` | `uuid` | null, FK → `profiles(id)` on delete set null | Super Admin |
| `rejection_reason` | `text` | null, check 10–1000 | Wajib bila `status='rejected'` |
| `reviewed_at` | `timestamptz` | null | |
| `created_at` | `timestamptz` | not null default `now()` | |

**Constraint tambahan:**
```sql
alter table business_verifications
  add constraint rejection_reason_required
  check (status <> 'rejected' or rejection_reason is not null);

alter table business_verifications
  add constraint review_fields_required
  check (status in ('pending') or (reviewed_by is not null and reviewed_at is not null));
```
- Partial unique index: hanya satu baris `pending` per bisnis.
  `create unique index business_verifications_one_pending on business_verifications (business_id) where status = 'pending';`
- Index: `(business_id, created_at desc)`, `(status)`.

### 13.5 `business_invitations`

| Kolom | Tipe | Constraint | Catatan |
|---|---|---|---|
| `id` | `uuid` | PK default `gen_random_uuid()` | |
| `email` | `text` | not null | Disimpan lowercase |
| `token_hash` | `text` | not null, unique | SHA-256 dari token acak; token plaintext tidak disimpan |
| `expires_at` | `timestamptz` | not null | Default rekomendasi: now() + 7 hari |
| `accepted_at` | `timestamptz` | null | Diisi sekali |
| `created_by` | `uuid` | not null, FK → `profiles(id)` on delete restrict | Harus `super_admin` |
| `revoked_at` | `timestamptz` | null | |
| `created_at` | `timestamptz` | not null default `now()` | |

**Index & constraint:**
- `create unique index business_invitations_token_hash_key on business_invitations (token_hash);`
- Partial unique index (satu undangan aktif per email):
  `create unique index business_invitations_active_email on business_invitations (lower(email)) where accepted_at is null and revoked_at is null;`
  **Catatan:** index ini tidak bisa memakai `now()`. Undangan kedaluwarsa namun belum di-revoke tetap menempati slot; server wajib me-revoke undangan kedaluwarsa sebelum membuat yang baru. Job pembersih berkala bersifat **[REKOMENDASI]**, bukan syarat.
- Index: `(email)`, `(expires_at)`.

### 13.6 `audit_logs`

| Kolom | Tipe | Constraint | Catatan |
|---|---|---|---|
| `id` | `uuid` | PK default `gen_random_uuid()` | |
| `actor_id` | `uuid` | null, FK → `profiles(id)` on delete set null | Null untuk anonim / gagal login |
| `action` | `text` | not null | Format `domain.event` (mis. `auth.login.success`) |
| `target_type` | `text` | null | `business`, `invitation`, `profile`, `auth` |
| `target_id` | `uuid` | null | |
| `metadata` | `jsonb` | not null default `'{}'` | Tanpa secret |
| `ip_address` | `inet` | null | **[REKOMENDASI]** untuk investigasi |
| `user_agent` | `text` | null | **[REKOMENDASI]** |
| `created_at` | `timestamptz` | not null default `now()` | |

**Index:** `(actor_id, created_at desc)`, `(action, created_at desc)`, `(target_type, target_id)`.
**Append-only:** tidak ada policy `update`/`delete`; insert hanya via service role.

### 13.7 Tambahan (Disetujui / Rekomendasi)

| Objek | Status | Alasan |
|---|---|---|
| `auth_rate_limits` (Postgres) | **FINAL (Q-07)** | Menyimpan counter per IP/email tanpa Redis |
| Function `public.is_super_admin()` (security definer, `search_path` dipin) | REKOMENDASI | Dipakai RLS policy; menghindari rekursi policy pada `profiles` |
| Function `public.current_business_id()` | REKOMENDASI | Mempermudah policy `businesses` |
| Trigger `handle_new_user()` | FINAL | Membuat `profiles` otomatis, role hardcoded `business` |

Tabel `auth_rate_limits` (Q-07):

| Kolom | Tipe | Catatan |
|---|---|---|
| `key` | `text` | PK; gabungan `action:identifier` (mis. `login:email`, `login:ip`) |
| `window_start` | `timestamptz` | Awal jendela hitung |
| `count` | `integer` | Jumlah percobaan dalam jendela |
| `expires_at` | `timestamptz` | Untuk pembersihan baris lama |

RLS: aktif, **tanpa policy** untuk `authenticated` — hanya diakses server via service role.

Trigger `set_updated_at()` dipakai untuk konsistensi `updated_at` di semua tabel.

### 13.8 RLS — Ringkasan Policy

| Tabel | Anonim | Business | Super Admin |
|---|---|---|---|
| `profiles` | ❌ | SELECT/UPDATE baris sendiri (kolom terbatas) | ALL |
| `businesses` | ❌ | SELECT/UPDATE bisnis sendiri (kolom terbatas) | ALL |
| `business_verifications` | ❌ | SELECT milik bisnis sendiri; INSERT pengajuan sendiri | ALL |
| `business_invitations` | ❌ | ❌ (tanpa akses) | ALL |
| `audit_logs` | ❌ | ❌ | SELECT |

Kolom yang **tidak boleh** di-update Business: `profiles.role`, `profiles.account_status`, `businesses.verification_status`, `businesses.verified_at`, `businesses.owner_id`.

Penerimaan undangan & pembuatan user dilakukan di server dengan service role — **bukan** oleh policy client.

---

## 14. Security Requirements

| ID | Requirement |
|---|---|
| SEC-001 | Role tidak boleh ditentukan oleh input pengguna. |
| SEC-002 | Role tidak dapat diubah melalui frontend. |
| SEC-003 | Service role key tidak boleh ada di client/bundle. |
| SEC-004 | Semua operasi sensitif dijalankan di server. |
| SEC-005 | RLS aktif dengan least privilege. |
| SEC-006 | Business hanya membaca/mengubah data miliknya. |
| SEC-007 | Super Admin memiliki otorisasi khusus (cek server + RLS). |
| SEC-008 | Rate limiting pada login, forgot password, register, accept-invitation. |
| SEC-009 | Anti user enumeration pada login dan forgot password. |
| SEC-010 | Validasi URL & input pengguna di server. |
| SEC-011 | Audit log untuk tindakan sensitif. |
| SEC-012 | Tidak mengekspos data bisnis/sensitif via API publik. |
| SEC-013 | Status verifikasi & role diperiksa pada setiap akses fitur terlindungi. |
| SEC-014 | Token undangan divalidasi server-side; entropi ≥ 32 byte; disimpan sebagai hash. |
| SEC-015 | Token undangan hanya dapat dipakai sekali; expire & revoke dihormati. |
| SEC-016 | Password tidak pernah dicatat di log atau audit metadata. |
| SEC-017 | Tidak pernah meminta password akun Google pengguna. |
| SEC-018 | Pesan error tidak membocorkan detail internal. |
| SEC-019 | Dependency & secret tidak di-commit ke repository. |
| SEC-020 | Header keamanan dasar diterapkan (HSTS, X-Content-Type-Options, frame-ancestors). **[REKOMENDASI]** |

**Catatan:** kepatuhan pada Supabase Auth bukan jaminan keamanan. Keamanan bergantung pada RLS, guard server, validasi, dan audit yang benar.

### 14.1 Batas Rate Limiting **[REKOMENDASI]**

Angka awal dapat disesuaikan setelah observasi; yang final adalah **adanya** batas per email dan per IP.

| Aksi | Batas |
|---|---|
| Login (gagal) | 5 / 15 menit per email; 20 / 15 menit per IP |
| Forgot password | 3 / jam per email; 10 / jam per IP |
| Registrasi | 5 / jam per IP |
| Kirim ulang verifikasi | 3 / 15 menit per email |
| Accept invitation | 10 / 15 menit per IP |

---

## 15. Routing and Authorization

### 15.1 Public Routes **[FINAL]**

| Route | Fungsi |
|---|---|
| `/auth` | Login + Registrasi (tab/mode) |
| `/auth/forgot-password` | Permintaan reset password |
| `/auth/reset-password` | Form password baru (butuh token recovery) |
| `/auth/accept-invitation` | Penerimaan undangan |

### 15.2 Route Teknis Tambahan **[REKOMENDASI]**

| Route | Fungsi | Alasan |
|---|---|---|
| `/auth/callback` | Menukar token verifikasi email / recovery menjadi sesi | Dibutuhkan Supabase Auth flow |
| `/auth/verify-email` | Halaman "cek email" + kirim ulang verifikasi | UX untuk AUTH-009 |
| `/business/verification-status` | Status verifikasi | ACC-003/005/006 |
| `/admin/businesses`, `/admin/businesses/[id]` | Review verifikasi minimal | VER-004–010 |

### 15.3 Protected Routes

| Route | Akses |
|---|---|
| `/admin/*` | `super_admin` saja |
| `/business/*` | `business` + `verified` + email terverifikasi |

### 15.4 Aturan Redirect **[FINAL]**

| Kondisi | Perilaku |
|---|---|
| Belum login → route terlindungi | Redirect `/auth?next=<path>` |
| `super_admin` → `/business/*` | 403 |
| `business` → `/admin/*` | 403 |
| `business` belum verifikasi email | `/business/verification-status` (mode verifikasi email) |
| `business` status ≠ `verified` | `/business/verification-status` |
| Role tidak dikenal | Logout + 403 |
| Setelah login | Sesuai tabel §10.8 |
| `next` param | Hanya terima path internal (cegah open redirect) |

### 15.5 Enforcement **[FINAL]**

- **Proxy (Next.js 16, sebelumnya `middleware`):** redirect cepat berbasis ada/tidaknya sesi. **Bukan** satu-satunya kontrol.
- **Server guard:** setiap halaman/aksi terlindungi memanggil helper `requireAuth()`, `requireRole()`, `requireVerifiedBusiness()`.
- **RLS:** lapisan terakhir; query tidak mengembalikan data di luar hak.
- **Client UI:** hanya menyembunyikan elemen, bukan otorisasi.

---

## 16. Error and Edge Cases

| ID | Kasus | Perilaku |
|---|---|---|
| EC-01 | Email sudah terdaftar saat registrasi | Pesan netral: "Jika email dapat digunakan, kami telah mengirim instruksi ke email tersebut." + audit `auth.register.duplicate` |
| EC-02 | Login dengan email belum terverifikasi | Kredensial benar → tampilkan opsi kirim ulang verifikasi |
| EC-03 | Tautan verifikasi kedaluwarsa | Halaman "tautan tidak valid" + tombol kirim ulang |
| EC-04 | Tautan verifikasi dibuka 2x | Percobaan kedua: pesan "email sudah terverifikasi" → arahkan login |
| EC-05 | Undangan kedaluwarsa | 410/notice "Undangan tidak valid atau sudah kedaluwarsa" |
| EC-06 | Undangan sudah diterima | Notice "Undangan sudah digunakan" + arahkan login |
| EC-07 | Undangan di-revoke | Sama seperti EC-05, tanpa membocorkan detail |
| EC-08 | Email login ≠ email undangan | Tolak; tampilkan email undangan; tidak ada opsi ganti email |
| EC-09 | Token undangan tidak ada di URL | Halaman error, bukan 500 |
| EC-10 | Double submit registrasi | Idempotent: satu user, satu business; cegah via disable + unique constraint |
| EC-11 | URL Google bukan domain Google | Validasi server menolak dengan pesan jelas |
| EC-12 | Business di-suspend saat sesi aktif | Request berikutnya ditolak guard → status page |
| EC-13 | Akun disabled saat sesi aktif | Logout paksa + pesan |
| EC-14 | Percobaan ubah role via request | Diabaikan/ditolak; audit `security.role_escalation_attempt` |
| EC-15 | Akses data bisnis lain | RLS mengembalikan kosong; audit opsional |
| EC-16 | Forgot password email tidak terdaftar | Pesan netral (sama dengan email terdaftar) |
| EC-17 | Reset password dengan token kedaluwarsa | Tolak + arahkan ke forgot password |
| EC-18 | Dua Super Admin approve bersamaan | Transisi status atomik; hanya satu yang berhasil; yang kedua mendapat "sudah diproses" |
| EC-19 | Business belum punya data bisnis (mis. invitation incomplete) | Guard mengarahkan ke form pelengkapan, bukan error |
| EC-20 | Email bounce / gagal kirim | Log error + tampilkan opsi kirim ulang. Retry otomatis maksimal 1x; selebihnya manual. **[REKOMENDASI]** |
| EC-21 | `next` param ke domain eksternal | Ditolak; fallback ke default redirect |
| EC-22 | Rate limit tercapai | 429 + pesan "Terlalu banyak percobaan, coba lagi nanti." |

---

## 17. Acceptance Criteria

### 17.1 Authentication

- [ ] **AC-AUTH-01** Login dengan kredensial valid mengarahkan `super_admin` ke `/admin` dan `business` verified ke `/business`.
- [ ] **AC-AUTH-02** Login dengan password salah menampilkan "Email atau password salah." tanpa membedakan email ada/tidak.
- [ ] **AC-AUTH-03** Login dengan email belum terverifikasi menampilkan opsi kirim ulang verifikasi.
- [ ] **AC-AUTH-04** Logout menghapus sesi; mengakses `/business` setelah logout → redirect `/auth`.
- [ ] **AC-AUTH-05** "Remember me" menghasilkan cookie persisten; tanpa remember me → session cookie.
- [ ] **AC-AUTH-06** Forgot password selalu menampilkan pesan netral, baik email terdaftar maupun tidak.
- [ ] **AC-AUTH-07** Reset password dengan token valid mengubah password; login dengan password baru berhasil.
- [ ] **AC-AUTH-08** Reset password dengan token kedaluwarsa ditolak.

### 17.2 Registration

- [ ] **AC-REG-01** Registrasi valid membuat user auth + profil (role `business`) + bisnis (`pending`).
- [ ] **AC-REG-02** Role tidak dapat dipilih/diubah dari form; nilai tersimpan selalu `business`.
- [ ] **AC-REG-03** Email verifikasi terkirim setelah registrasi.
- [ ] **AC-REG-04** Business belum verifikasi email tidak dapat mengakses `/business/*`.
- [ ] **AC-REG-05** Setelah verifikasi email, halaman status menampilkan "menunggu review".
- [ ] **AC-REG-06** Data bisnis tidak valid (URL bukan Google) ditolak di server.

### 17.3 Invitation

- [ ] **AC-INV-01** Super Admin membuat undangan; token tersimpan sebagai hash (tidak ada plaintext di DB).
- [ ] **AC-INV-02** Undangan valid dapat diterima; `accepted_at` terisi; token tidak dapat dipakai lagi.
- [ ] **AC-INV-03** Undangan kedaluwarsa ditolak.
- [ ] **AC-INV-04** Undangan di-revoke ditolak.
- [ ] **AC-INV-05** Penerimaan dengan email berbeda ditolak.
- [ ] **AC-INV-06** Setelah penerimaan, status bisnis `pending` sampai disetujui Super Admin.

### 17.4 Verification

- [ ] **AC-VER-01** Super Admin melihat daftar pengajuan `pending`.
- [ ] **AC-VER-02** Approve mengubah status ke `verified` + `verified_at` dan Business mendapat akses.
- [ ] **AC-VER-03** Reject tanpa alasan ditolak oleh validasi; dengan alasan tersimpan & terlihat Business.
- [ ] **AC-VER-04** Suspend mencabut akses Business pada request berikutnya.
- [ ] **AC-VER-05** Setiap keputusan muncul di `business_verifications` dan `audit_logs`.
- [ ] **AC-VER-06** Business tidak dapat mengubah `verification_status` sendiri.

### 17.5 Authorization & Security

- [ ] **AC-SEC-01** Business A tidak dapat membaca/mengubah data Business B (dibuktikan test RLS dengan user nyata).
- [ ] **AC-SEC-02** Business tidak dapat meng-update `profiles.role`.
- [ ] **AC-SEC-03** Business tidak dapat membaca `business_invitations`.
- [ ] **AC-SEC-04** `SUPABASE_SERVICE_ROLE_KEY` tidak ditemukan di bundle client.
- [ ] **AC-SEC-05** Akses `/admin/*` oleh Business → 403.
- [ ] **AC-SEC-06** Endpoint login/forgot password memiliki rate limit.
- [ ] **AC-SEC-07** Aksi sensitif tercatat di `audit_logs` tanpa secret.
- [ ] **AC-SEC-08** Middleware bukan satu-satunya kontrol; guard server menolak akses meski middleware dilewati.

### 17.6 UI/UX

- [ ] **AC-UI-01** Login & Register berada di satu route `/auth` dengan mode terpisah.
- [ ] **AC-UI-02** Light/Dark/System berfungsi dan persist.
- [ ] **AC-UI-03** Show/hide password berfungsi dan memiliki `aria-label`.
- [ ] **AC-UI-04** Layout responsif di 360px, 768px, 1280px.
- [ ] **AC-UI-05** Form menampilkan error per-field dan error global.
- [ ] **AC-UI-06** Semua teks UI berbahasa Indonesia (kecuali istilah teknis).

---

## 18. Future Considerations

Tidak dispesifikasikan pada fase ini. Dicatat agar tidak hilang:

- Multi-bisnis per akun / multi-cabang.
- Role tambahan (Manager, Staff) — memerlukan desain ulang otorisasi.
- Social login.
- 2FA untuk Super Admin.
- Email provider dengan template kustom & tracking bounce.
- Job pembersih undangan kedaluwarsa.
- Upload file bukti verifikasi (object storage).
- Riwayat perubahan data bisnis (versioning).
- Notifikasi email saat status verifikasi berubah.
- SSO / audit export.
- API publik dengan token.

---

## 19. Status Keputusan

### 19.1 Sudah Dikonfirmasi (2026-12-08)

| # | Keputusan | Dampak |
|---|---|---|
| Q-01 | Satu akun Business = **tepat satu bisnis**. | `businesses.owner_id` unik. |
| Q-02 | Business **boleh** mengajukan ulang setelah ditolak. | Transisi `rejected → pending`; entri verifikasi baru. |
| Q-03 | Restore dari `suspended` kembali ke **`pending`**, lalu wajib diverifikasi ulang. | Transisi `suspended → pending`. |
| Q-04 | Perubahan data bisnis setelah `verified` **tidak** memicu review ulang; perubahan dicatat di audit log. | Status tetap `verified`. |
| Q-05 | Email dikirim melalui **Resend** (SMTP Resend di Supabase atau Resend API di server). | Dependency, env `RESEND_API_KEY`, verifikasi domain. |
| Q-06 | Reset password **memutus sesi lain**, sesi saat ini tetap aktif. | Konfigurasi revoke session + redirect. |
| Q-07 | Rate limiting disimpan di **tabel Postgres** (`auth_rate_limits`). | Tanpa Redis; migration tambahan. |
| Q-08 | Upload file bukti verifikasi **tidak diperlukan** pada fase ini. | Tidak ada storage/upload; `evidence_url` hanya referensi URL opsional. |
| Q-09 | Super Admin tambahan **ditunda**; fase ini hanya bootstrap satu Super Admin. | Tidak ada undangan admin; role tetap dua. |
| Q-09a | Penanda `is_owner` (admin bawaan vs undangan) **ditunda**. | Tidak ada kolom tambahan sekarang. |
| Q-10 | Checkbox Syarat & Ketentuan / Kebijakan Privasi **wajib** dan divalidasi server. | `REG-012`, `UI-013`. |
| Q-11 | Gunakan **versi stable terbaru**; versi aktual di-pin dan dicatat saat Phase 0. | Tidak ada versi dikarang di dokumen. |
| Q-12 | **Vitest + Playwright**; **Tailwind CSS + shadcn/ui**. | Dependency testing & styling. |

### 19.2 Terbuka (tidak memblokir implementasi)

| # | Pertanyaan | Catatan |
|---|---|---|
| O-01 | Package manager? | **[REKOMENDASI]** npm (default Node) kecuali ada preferensi lain. |
| O-02 | Deployment target? | Belum diputuskan; tidak memengaruhi skema auth. |
| O-03 | Domain pengirim & verifikasi domain Resend? | Operasional, dibutuhkan saat T-404. |
| O-04 | URL final halaman Syarat & Ketentuan / Privasi? | Sementara boleh placeholder; checkbox tetap wajib. |

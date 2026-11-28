# 📦 KirimCepat — Layanan Pelacakan Paket & Ekspedisi Jawa Timur (K13)

Aplikasi berbasis web layanan ekspedisi dan logistik antarkota di wilayah Jawa Timur. Dirancang dengan kalkulasi ongkos kirim cerdas (membandingkan berat aktual dan volumetrik), generator nomor resi otomatis, pelacakan paket publik *real-time*, dashboard kurir berbasis status *forward-only*, serta implementasi pipeline CI/CD otomatis menggunakan Jenkins dan Docker Multi-stage build.

Projek ini dikembangkan sebagai Tugas Besar mata kuliah Cloud Computing — **Kelompok 13 (K13)**.

---

## 📖 Tentang KirimCepat

**KirimCepat** hadir untuk mempermudah operasional pengiriman barang bagi perorangan maupun UMKM di seluruh Jawa Timur. Sistem ini mengintegrasikan seluruh alur rantai pengiriman paket mulai dari pembuatan resi instan hingga paket tiba di tangan penerima dengan transparansi dan efisiensi tinggi:

- **Pembuatan Pengiriman Cepat & Resi Otomatis:** Pengirim cukup menginput data pengirim, penerima, dan spesifikasi paket (berat dan dimensi $P \times L \times T$). Nomor resi dibuat otomatis oleh sistem tanpa input manual dengan format standar: `KC` + `YYYYMMDD` + `6 digit nomor urut harian` (contoh: `KC20261129000001`).
- **Kalkulasi Ongkir Cerdas & Akurat:** Ongkir dihitung secara adil dan transparan dengan membandingkan berat aktual dengan berat volumetrik:
  $$\text{Berat Volumetrik (kg)} = \frac{\text{Panjang (cm)} \times \text{Lebar (cm)} \times \text{Tinggi (cm)}}{6000}$$
  Biaya pengiriman dihitung dari berat terbesar yang dibulatkan ke atas per kilogram, lalu dikalikan dengan tarif zona tujuan di Jawa Timur:
  - **Zona 1 (Gerbangkertosusila):** Surabaya, Sidoarjo, Gresik, Mojokerto, Lamongan — *Rp 8.000 / kg*
  - **Zona 2 (Malang Raya & Tapal Kuda):** Malang, Batu, Pasuruan, Probolinggo, Jember — *Rp 12.000 / kg*
  - **Zona 3 (Mataraman & Madura):** Kediri, Madiun, Bojonegoro, Banyuwangi, Bangkalan, Sumenep — *Rp 15.000 / kg*
- **Pelacakan Resi Publik Real-Time:** Penerima atau pelanggan dapat memeriksa status paket dan riwayat perjalanannya secara publik tanpa harus login. Menjaga privasi dengan tidak mengekspos nomor telepon maupun alamat lengkap di halaman publik.
- **Portal Kurir & Validasi Status *Forward-Only*:** Kurir yang terotentikasi dapat memperbarui status paket pada dashboard pengiriman. Status divalidasi secara berurutan dan tidak dapat dibalik, diulang, atau dilewati:
  $$\text{DIBUAT} \longrightarrow \text{DIJEMPUT} \longrightarrow \text{TRANSIT} \longrightarrow \text{DIANTAR} \longrightarrow \text{DITERIMA}$$
- **Healthcheck & Cloud-Ready:** Endpoint khusus `GET /health` untuk memantau status aplikasi dan kesiapan koneksi database, mendukung pemantauan performa otomatis serta *smoke testing* pipeline.

---

## 👥 Anggota Kelompok & Peran
| Nama | NIM | Peran |
| :--- | :--- | :--- |
| **Muhammad Naufal Thariqul Fata** | 102062400023 | Tech Lead / Backend |
| **Vincent Imanuel Putra** | 102062400026 | DevOps Engineer |
| **Shandy Okta ramadhani** | 102062400136 | Container Engineer |
| **Jiyu Danjiki Ake Heriyanto** | 102062400152 | QA Engineer & Tech Writer |

---

## 🛠️ Tech Stack & Dependensi

Stack teknologi yang digunakan telah disesuaikan langsung dengan dependensi aktif projek ini:

- **Backend & Core:**
  - **Framework:** [Laravel 13](https://laravel.com/) (v13.42)
  - **Runtime:** PHP 8.4 (kompatibel PHP ^8.3)
  - **CLI Tools:** Laravel Artisan & [Laravel Tinker](https://github.com/laravel/tinker) v3.1
- **Frontend & UI:**
  - **Template Engine:** Laravel Blade Template
  - **CSS Framework:** [Tailwind CSS v4](https://tailwindcss.com/) (`@tailwindcss/vite` ^4.0)
  - **Build Tool / Bundler:** [Vite 8](https://vitejs.dev/) (`laravel-vite-plugin` ^3.1)
  - **Task Runner:** Concurrently (^10.0)
- **Database & Storage:**
  - **Relational Database:** MySQL 8.4 (Production / Docker) & MySQL 8.0+ (Local)
  - **In-Memory Database:** SQLite (digunakan untuk eksekusi automated test)
  - **Session, Cache & Queue:** Database Driver
- **Testing & Quality Assurance:**
  - **Testing Framework:** [PHPUnit 12](https://phpunit.de/) (`phpunit/phpunit` ^12.5)
  - **Mocking Library:** Mockery (^1.6)
  - **Code Style & Formatting:** Laravel Pint (^1.27)
- **Containerization & Deployment:**
  - **Container:** Docker Multi-stage Build (`php:8.4-apache` & `node:22-slim`)
  - **Orchestration:** Docker Compose (v2)
  - **Web Server:** Apache HTTP Server 2.4 (`mod_rewrite` enabled)
- **CI/CD Pipeline:**
  - **Automation Server:** Jenkins Multibranch Pipeline
  - **Registry:** Docker Hub (`vincent772/kirimcepat`)
  - **Integration:** GitHub Webhook & Ngrok Tunneling

---

## 🚀 Panduan Instalasi & Menjalankan Aplikasi

Aplikasi dapat dijalankan melalui dua cara: **Lokal (Native)** atau **Docker Compose**.

### Prasyarat Sistem
Pastikan perangkat Anda telah terinstal:
- **Git**
- **PHP >= 8.3** (disarankan PHP 8.4) beserta ekstensi: `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`, `curl`, `bcmath`
- **Composer >= 2.x**
- **Node.js >= 20.x** & **NPM**
- **MySQL Server >= 8.0** (atau MariaDB setara)
- *(Opsional)* **Docker & Docker Desktop** jika ingin menjalankan via container

---

### Cara 1: Menjalankan Secara Lokal (Native Development)

#### 1. Clone Repository
Buka terminal dan clone repository KirimCepat:
```bash
git clone https://github.com/nflfataa/KirimCepat.git
cd KirimCepat
```

#### 2. Install Dependensi PHP (Backend)
Jalankan Composer untuk mengunduh semua library PHP:
```bash
composer install
```

#### 3. Konfigurasi Environment File
Salin file `.env.example` menjadi `.env`:
- **Linux / macOS / Git Bash:**
  ```bash
  cp .env.example .env
  ```
- **Windows Command Prompt (CMD):**
  ```cmd
  copy .env.example .env
  ```
- **Windows PowerShell:**
  ```powershell
  Copy-Item .env.example .env
  ```

#### 4. Generate Application Encryption Key
Buat kunci aplikasi Laravel:
```bash
php artisan key:generate
```

#### 5. Siapkan Database MySQL
Pastikan layanan database MySQL Anda sedang berjalan. Buat sebuah database baru bernama `kirimcepat`:
```sql
CREATE DATABASE kirimcepat;
```

Buka file `.env` di text editor dan sesuaikan konfigurasi database sesuai dengan kredensial MySQL lokal Anda:
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=kirimcepat
DB_USERNAME=root
DB_PASSWORD=
```

#### 6. Jalankan Migrasi & Database Seeder
Jalankan migrasi tabel beserta *seeder* untuk mengisi data zona pengiriman Jawa Timur dan akun default kurir:
```bash
php artisan migrate --seed
```
> **Catatan Seeder:**
> Perintah di atas akan mengeksekusi `ZoneSeeder` (data zona tarif pengiriman se-Jawa Timur) dan `CourierSeeder` (akun kurir untuk pengujian).

#### 7. Install Dependensi Frontend & Compile Asset
Install pustaka JavaScript dan *compile* asset Tailwind CSS menggunakan Vite:
```bash
npm install
npm run build
```
*(Opsional)* Jika Anda ingin mengembangkan tampilan dengan *hot reload*, jalankan:
```bash
npm run dev
```

#### 8. Jalankan Server Aplikasi
Jalankan local development server Laravel:
```bash
php artisan serve
```

Aplikasi sekarang sudah berjalan dan dapat diakses melalui browser di:
👉 **[http://localhost:8000](http://localhost:8000)**

---

### Cara 2: Menjalankan Menggunakan Docker Compose

Jika Anda ingin menjalankan aplikasi secara terisolasi tanpa perlu menginstal PHP/Node/MySQL secara lokal:

1. **Salin file `.env` dan siapkan konfigurasi:**
   ```bash
   cp .env.example .env
   ```
2. **Generate `APP_KEY` untuk Docker:**
   ```bash
   docker run --rm php:8.4-cli php -r "echo 'base64:'.base64_encode(random_bytes(32)).PHP_EOL;"
   ```
   Salin hasil output ke dalam variabel `APP_KEY=` di file `.env`.
3. **Bangun dan jalankan kontainer secara lokal:**
   ```bash
   docker compose -f compose.yaml -f compose.local.yaml up -d --build
   ```
4. **Akses aplikasi:**
   Container otomatis melakukan migrasi database melalui script entrypoint. Aplikasi siap dibuka di:
   👉 **[http://localhost:8000](http://localhost:8000)**

---

## 🔑 Kredensial & Navigasi Halaman

Setelah aplikasi berjalan, Anda dapat mengakses fitur-fitur berikut:

| Halaman | URL | Keterangan & Hak Akses |
| :--- | :--- | :--- |
| **Beranda & Cek Ongkir** | `http://localhost:8000/` | Halaman landing page dan kalkulator estimasi ongkir publik |
| **Kirim Paket** | `http://localhost:8000/kirim` | Formulir pembuatan pengiriman dan penerbitan resi unik otomatis |
| **Lacak Resi** | `http://localhost:8000/lacak` | Pelacakan status dan histori perjalanan paket publik |
| **Login Kurir** | `http://localhost:8000/kurir/masuk` | Halaman autentikasi khusus kurir ekspedisi |
| **Dashboard Kurir** | `http://localhost:8000/kurir` | Manajemen status paket (*Forward-only updates*) |
| **Health Check** | `http://localhost:8000/health` | Verifikasi status aplikasi dan koneksi database |

### Akun Kurir Demo (Hasil Seeder)
Gunakan akun ini untuk masuk ke portal kurir:
- **Email:** `kurir@kirimcepat.test`
- **Password:** `password`

---

## 🧪 Menjalankan Automated Tests

Aplikasi dilengkapi pengujian unit dan integrasi otomatis (PHPUnit) dengan database in-memory SQLite:

```bash
# Menjalankan seluruh test suite
php artisan test

# Atau menggunakan PHPUnit langsung
./vendor/bin/phpunit
```

Untuk memeriksa dan memperbaiki gaya penulisan kode PHP sesuai standar PSR:
```bash
./vendor/bin/pint
```

---

## 🔄 Alur CI/CD Jenkins Pipeline

Pipeline Jenkins Multibranch diatur melalui file `Jenkinsfile` dengan alur pengujian dan deployment bertahap:
1. **Checkout:** Mengambil source code dari branch terkait di GitHub.
2. **Test:** Menjalankan `php artisan test` di dalam Docker build stage target `test`. Jika pengujian gagal, build langsung dihentikan.
3. **Build Image:** Membangun image Docker production multi-stage (`assets`, `vendor-prod`, `production`).
4. **Push Image:** *(Hanya pada branch `main`)* Mendorong image dengan tag build dan `latest` ke Docker Hub.
5. **Deploy:** *(Hanya pada branch `main`)* Menjalankan `docker compose up -d` di server target.
6. **Smoke Test:** Memvalidasi status endpoint `http://localhost:8000/health` untuk memastikan aplikasi dan database berjalan normal.

# Laporan Tugas Besar 2 — Deploy Aplikasi KirimCepat (K13) ke Microsoft Azure (IaaS & PaaS)

> **Catatan Tech Writer:** Dokumen ini berisi draf lengkap bagian **Azure Challenge Engineer & Tech Writer** serta kerangka laporan 9 bagian sesuai Panduan Tugas Besar 2. Bagian bertanda `[Lampirkan Screenshot ...]` diisi dengan tangkapan layar dari Azure Portal / terminal setelah seluruh jalur selesai diuji, lalu di-export menjadi **`Kelompok13_KirimCepat_TugasAzure.pdf`**.

---

## 1. Identitas Kelompok & Informasi Aplikasi

- **Kelompok / Studi Kasus:** K13 — **KirimCepat** (Layanan Pelacakan Paket & Ekspedisi Jawa Timur)
- **Link Repository:** `https://github.com/nflfataa/KirimCepat`
- **URL Jalur IaaS (Azure VM):** `http://<IP_PUBLIK_VM>` *(isi dengan IP publik `vm-k13-kirimcepat`)*
- **URL Jalur PaaS (App Service):** `https://web-k13-kirimcepat.azurewebsites.net`
- **Region Azure:** `Indonesia Central` (`indonesiacentral`)
- **Resource Group:** `rg-k13-kirimcepat`

### Pembagian Peran Kelompok
| Nama | NIM | Peran Tugas Besar 2 | Tanggung Jawab Utama |
| :--- | :--- | :--- | :--- |
| Muhammad Naufal Thariqul Fata | 102062400023 | Cloud Lead / Pemilik Langganan | Langganan Azure for Students, RG, tag, IAM Contributor, budget alert $10 |
| Vincent Imanuel Putra | 102062400026 | PaaS Engineer | App Service Plan F1, Web App, Deployment Center + GitHub Actions, MySQL Flexible Server, App settings, migrasi & seeder |
| Shandy Okta Ramadhani | 102062400136 | IaaS Engineer | VM Ubuntu, SSH key, NSG, Docker Compose dari Docker Hub, uji persistensi & restart |
| Jiyu Danjiki Ake Heriyanto | 102062400152 | Azure Challenge Engineer & Tech Writer | Tantangan K13 (IaC Bicep di `infra/`), diagram arsitektur, tabel IaaS vs PaaS, estimasi biaya, penyusunan laporan |

---

## 2. Diagram Arsitektur Akhir

Diagram berikut menggambarkan keseluruhan arsitektur **KirimCepat** di Microsoft Azure yang mencakup Jalur A (IaaS), Jalur B (PaaS), dan Jalur C (Tantangan K13: Infrastructure as Code menggunakan Azure Bicep).

```mermaid
flowchart TB
    Dev["Developer / Tim K13"] -->|"Push ke branch main"| GH["GitHub Repository (nflfataa/KirimCepat)"]
    Dev -->|"Jalankan ./infra/deploy.sh"| Bicep["Tantangan K13: Azure Bicep (folder infra/)"]

    GH -->|"Pipeline Tugas Besar 1 (Jenkins)"| DH["Docker Hub (vincent772/kirimcepat)"]
    GH -->|"CI/CD GitHub Actions (Deployment Center)"| WebApp

    subgraph RG["Resource Group: rg-k13-kirimcepat (Indonesia Central) | Tags: kelompok=K13, matakuliah=komputasi-awan"]
        subgraph IaaS["Jalur A - IaaS"]
            NSG["NSG vm-k13-kirimcepat-nsg (Inbound: 22, 80, 443)"]
            VM["VM Ubuntu vm-k13-kirimcepat"]
            DC["Docker Compose: App Container + MySQL Container (db_data volume)"]
            NSG --> VM --> DC
        end

        subgraph PaaS["Jalur B - PaaS"]
            ASP["App Service Plan asp-k13-kirimcepat (Linux F1)"]
            WebApp["Web App web-k13-kirimcepat (PHP 8.4 + App Settings)"]
            DB["MySQL Flexible Server db-k13-kirimcepat (Burstable B1ms, TLS, Firewall Azure)"]
            ASP --- WebApp
            WebApp -->|"Koneksi Terenkripsi (SSL/TLS)"| DB
        end
    end

    DH -->|"docker compose pull"| DC
    Bicep -->|"Provision 1 Perintah (Ekspansi Kota Baru)"| PaaS

    User["Pengguna / Asprak"] -->|"http://<IP_PUBLIK_VM>"| NSG
    User -->|"https://web-k13-kirimcepat.azurewebsites.net"| WebApp
```

---

## 3. Bukti Tata Kelola (Cloud Lead)
- `[Lampirkan Screenshot Cek Kesiapan Azure for Students: region yang diizinkan (Indonesia Central) & sisa kredit]`
- `[Lampirkan Screenshot daftar resource di rg-k13-kirimcepat beserta Tag kelompok=K13 & matakuliah=komputasi-awan]`
- `[Lampirkan Screenshot IAM Role Assignment (Contributor untuk semua anggota)]`
- `[Lampirkan Screenshot Budget Alert $10 dengan threshold 50% dan 90%]`

---

## 4. Bukti Jalur IaaS — Azure VM + Docker Compose (IaaS Engineer)
- `[Lampirkan Screenshot Overview VM vm-k13-kirimcepat (nama + IP publik)]`
- `[Lampirkan Screenshot Inbound Security Rules NSG (port 22, 80, 443; port 3306 tidak dibuka)]`
- `[Lampirkan Screenshot output docker compose ps]`
- `[Lampirkan Screenshot aplikasi KirimCepat diakses lewat http://<IP_PUBLIK_VM>]`
- `[Lampirkan Screenshot uji persistensi (docker compose down && docker compose up -d, data tetap ada)]`
- `[Lampirkan Screenshot uji restart VM (container otomatis berjalan kembali)]`

---

## 5. Bukti Jalur PaaS — App Service + MySQL Flexible Server (PaaS Engineer)
- `[Lampirkan Screenshot konfigurasi App Service Plan asp-k13-kirimcepat dan Web App web-k13-kirimcepat]`
- `[Lampirkan Screenshot Environment variables / App Settings (nilai rahasia disamarkan)]`
- `[Lampirkan Screenshot Deployment Center & run GitHub Actions berwarna hijau]`
- `[Lampirkan Screenshot konfigurasi MySQL Flexible Server db-k13-kirimcepat dan Networking/Firewall]`
- `[Lampirkan Screenshot aplikasi berjalan di https://web-k13-kirimcepat.azurewebsites.net dan respons /health]`

---

## 6. Bukti CI/CD (Push ke `main`)
- `[Lampirkan Screenshot tampilan footer/versi sebelum push]`
- `[Lampirkan Screenshot run GitHub Actions setelah push]`
- `[Lampirkan Screenshot tampilan footer/versi sesudah push di URL azurewebsites.net]`
- **Catatan Waktu Deploy:**
  - Waktu dari `git push` ke `main` sampai live di App Service (GitHub Actions): `... menit ... detik` *(isi setelah uji CI/CD)*
  - Perbandingan dengan waktu pipeline Jenkins + VM (Tugas Besar 1): `... menit ... detik`

---

## 7. Bukti Tantangan Azure Khusus — K13: Infrastructure as Code (`infra/`)

### Kebutuhan Bisnis & Solusi
Startup ekspedisi **KirimCepat** beroperasi di berbagai kota di Jawa Timur (Surabaya, Malang, Kediri, dan seterusnya). Saat membuka cabang di kota baru, tim membutuhkan lingkungan cloud yang dapat dibuat ulang secara cepat, seragam, bebas salah ketik konfigurasi manual, serta aman tanpa menyimpan kredensial di repository.

Solusi diimplementasikan menggunakan **Azure Bicep** pada folder `infra/`:
- [`infra/main.bicep`](../infra/main.bicep): Template tingkat subscription (`targetScope = 'subscription'`) yang otomatis membuat **Resource Group** (`rg-k13-kirimcepat[-<kota>]`) dengan tag wajib (`kelompok=K13`, `matakuliah=komputasi-awan`), lalu memanggil modul `resources.bicep`.
- [`infra/resources.bicep`](../infra/resources.bicep): Modul tingkat resource group yang men-deploy **App Service Plan Linux F1**, **Azure Database for MySQL Flexible Server (Burstable `Standard_B1ms`, 20 GB)** + firewall khusus layanan Azure (`0.0.0.0`) + database `kirimcepat`, serta **Web App (`PHP|8.4`, HTTPS-only)** lengkap dengan seluruh **App Settings** produksi (`APP_ENV`, `APP_KEY`, `DB_HOST`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`, `MYSQL_ATTR_SSL_CA`, dan driver database).
- [`infra/deploy.sh`](../infra/deploy.sh) & [`infra/deploy.ps1`](../infra/deploy.ps1): Skrip pembungkus satu perintah untuk men-deploy seluruh infrastruktur (misalnya `./infra/deploy.sh malang` untuk cabang Malang). Nilai sensitif (`dbAdminPassword` dan `appKey`) tidak di-hardcode di kode melainkan dibaca via parameter `@secure()`.
- [`infra/destroy.sh`](../infra/destroy.sh): Skrip pembersihan resource group uji coba agar kredit Azure for Students tetap hemat.

### Bukti yang Dilampirkan
- `[Lampirkan Screenshot eksekusi satu perintah ./infra/deploy.sh malang di Azure Cloud Shell / terminal]`
- `[Lampirkan Screenshot output az resource list -g rg-k13-kirimcepat-malang -o table yang memperlihatkan RG, ASP, Web App, dan MySQL Flexible Server terbentuk]`
- `[Lampirkan Screenshot daftar nama App Settings via az webapp config appsettings list ... --query "[].name" -o table (tanpa menampilkan nilai password)]`
- `[Lampirkan Screenshot tampilan Resource Group ekspansi kota di Azure Portal sebelum dihapus dengan ./infra/destroy.sh malang]`

---

## 8. Perbandingan IaaS vs PaaS, Estimasi Biaya, dan Rekomendasi

### A. Tabel Perbandingan IaaS vs PaaS (KirimCepat)

| Aspek Perbandingan | Jalur A — IaaS (Azure VM + Docker Compose) | Jalur B — PaaS (App Service + MySQL Flexible Server) |
| :--- | :--- | :--- |
| **Komponen yang dikelola tim** | OS Ubuntu, patch keamanan, firewall OS/NSG, instalasi Docker Engine, konfigurasi `compose.yaml`, container app + container MySQL, volume backup, swap memory. | Hanya kode aplikasi Laravel, konfigurasi runtime/startup command, dan Environment Variables (App Settings). OS, runtime PHP, patching, dan server database dikelola Azure. |
| **Jumlah langkah deploy** | Banyak langkah manual di awal (buat VM, SSH, pasang Docker, setup swap, salin `.env` & `compose.yaml`, `docker compose pull && up -d`). | Lebih ringkas setelah provisioning (hubungkan Deployment Center ke GitHub, isi App Settings, jalankan migrasi/seeder); deploy selanjutnya cukup `git push` atau 1 perintah IaC Bicep (`./infra/deploy.sh`). |
| **Waktu dari push sampai live** | Mengikuti pipeline Jenkins + build Docker image + push Docker Hub + pull/restart di VM *(isi durasi aktual saat demo, mis. ~X menit)*. | Otomatis via GitHub Actions dari Deployment Center *(isi durasi aktual setelah uji CI/CD, mis. ~Y menit)*. |
| **Cara melihat log** | SSH ke VM lalu jalankan `docker compose logs -f app` atau `docker compose logs db`. | Langsung dari Azure Portal melalui menu **Monitoring → Log stream** atau tab **GitHub Actions** untuk log build/deploy. |
| **Cara scaling** | Manual: resize ukuran VM (vertical scaling, butuh restart/downtime singkat) atau tambah VM + load balancer sendiri. | Cukup ubah tier App Service Plan (misal F1 → B1/S1) dan geser slider instance count (scale out otomatis pada tier Standard ke atas) serta naikkan SKU Flexible Server. |
| **Kendala yang ditemui** | RAM VM gratis (1 GB pada B1s) terbatas sehingga rawan OOM jika tanpa swap; perlu konfigurasi NSG dan menjaga agar port 3306 tidak terbuka ke publik. | Kuota CPU F1 terbatas 60 menit/hari (error 403 jika habis); perbedaan cara serving Laravel (Nginx/document root) dan kewajiban koneksi SSL/TLS (`MYSQL_ATTR_SSL_CA`) ke Flexible Server. |

---

### B. Estimasi Biaya Bulanan (Azure Pricing Calculator)

> **Catatan:** Estimasi di bawah mengacu pada tarif referensi **Azure Pricing Calculator** (region **Southeast Asia / Indonesia Central**, 730 jam/bulan, kurs USD). **Wajib buka [Azure Pricing Calculator](https://azure.microsoft.com/en-us/pricing/calculator/), masukkan komponen di bawah, lalu lampirkan screenshot dan tautan (Share link) estimasi di laporan PDF.**

#### Skenario 1: Skala Praktikum (Tier yang Dipakai Saat Ini — Azure for Students)
| Komponen | Spesifikasi / Tier | Estimasi Biaya / Bulan (USD) | Keterangan |
| :--- | :--- | :---: | :--- |
| **Jalur IaaS — Virtual Machine** | Linux Ubuntu, `B1s` / `B2ats v2` (1 vCPU, 1 GB RAM) + OS Disk 30 GB | ~$0.00 *(gratis 12 bulan)* / ~$7.59–$10.00 normal | Masuk kuota gratis 750 jam/bulan tahun pertama akun baru |
| **Jalur IaaS — Public IP & Bandwidth** | 1 Static Public IP + outbound traffic kecil | ~$3.65 | Biaya IP statis standar |
| **Jalur PaaS — App Service** | Linux Plan `F1` (Free, 60 menit CPU/hari) | $0.00 | Gratis |
| **Jalur PaaS — MySQL Flexible Server** | Burstable `Standard_B1ms` (1 vCore, 2 GB RAM, 20 GB storage) | ~$0.00 *(gratis 12 bulan)* / ~$14.70 normal | Masuk kuota gratis 750 jam/bulan tahun pertama akun baru |
| **Total Skala Praktikum (dengan kuota gratis 12 bulan)** | **Jalur IaaS vs Jalur PaaS** | **~$3.65 (IaaS)** vs **$0.00 (PaaS)** | Sangat aman di bawah batas kredit $100 dan budget alert $10 |

#### Skenario 2: Skala Produksi Kecil (24/7 Non-Free Tier)
| Jalur | Komponen & Spesifikasi | Estimasi Biaya / Bulan (USD) | Total per Jalur (USD) |
| :--- | :--- | :---: | :---: |
| **Jalur A — IaaS** | VM Linux `Standard_B2s` (2 vCPU, 4 GB RAM, 730 jam) | ~$30.37 | **~$38.70 / bulan** |
| | Managed OS Disk Standard SSD 32 GB + Public IP | ~$8.33 | |
| **Jalur B — PaaS** | App Service Plan Linux `B1` Basic (1 vCPU, 1.75 GB RAM, unlimited CPU, custom domain + SSL) | ~$13.14 | **~$27.84 – $30.00 / bulan** *(dengan B1)* atau **~$84.00 / bulan** *(jika pakai `S1` Standard)* |
| | Azure Database for MySQL Flexible Server `Standard_B1ms` (20 GB storage + backup) | ~$14.70 | |

- `[Lampirkan Screenshot Azure Pricing Calculator — Skenario 1 & Skenario 2]`
- **Tautan Estimasi Azure Pricing Calculator:** `https://azure.com/e/...` *(tempel link Share dari Pricing Calculator)*

---

### C. Rekomendasi Kelompok untuk Startup KirimCepat

Berdasarkan hasil perbandingan operasional dan estimasi biaya di atas, **kelompok K13 merekomendasikan Jalur B (PaaS — Azure App Service + Azure Database for MySQL Flexible Server)** sebagai arsitektur produksi utama untuk startup **KirimCepat**. Pada skala produksi kecil, kombinasi App Service `B1` dan MySQL Flexible Server `B1ms` (~$28/bulan) justru lebih hemat sekitar 25% dibandingkan VM `B2s` (~$39/bulan), sekaligus menghilangkan beban operasional pengelolaan OS, patching keamanan, konfigurasi Docker host, dan manajemen backup database manual sehingga tim developer dapat fokus penuh pada pengembangan fitur bisnis ekspedisi.

Selain keunggulan biaya dan efisiensi operasional, Jalur PaaS juga terintegrasi langsung dengan solusi **Infrastructure as Code (Bicep)** pada folder `infra/`. Ketika KirimCepat melakukan ekspansi operasional ke kota baru di Jawa Timur, tim cukup menjalankan satu perintah deployment untuk membentuk seluruh environment App Service, MySQL terkelola, firewall, dan App Settings secara konsisten dalam hitungan menit. Jalur IaaS (VM) tetap relevan hanya jika di masa depan KirimCepat membutuhkan kontrol level OS khusus atau menjalankan workload container kompleks yang tidak didukung oleh App Service standar.

---

## 9. Kontribusi Anggota, Kendala, dan Solusi
- **Kontribusi Tiap Anggota:** *(ringkasan pekerjaan nyata tiap anggota + bukti commit di repository)*
- **Kendala & Solusi:** *(catat kendala nyata yang ditemui tim selama praktikum Azure, misalnya error region `RequestDisallowedByAzure`, koneksi SSL MySQL, kuota F1, dll.)*

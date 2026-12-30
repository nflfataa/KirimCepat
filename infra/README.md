# Infrastructure as Code (IaC) — Tantangan Azure K13 (KirimCepat)

Folder `infra/` berisi template **Azure Bicep** dan skrip satu perintah untuk membuat ulang seluruh lingkungan PaaS **KirimCepat** secara cepat dan konsisten saat ekspansi ke kota baru di Jawa Timur.

## Sumber Daya yang Dibuat Otomatis
Dalam satu perintah deployment (`az deployment sub create`), Bicep akan membentuk:
1. **Resource Group** (`rg-k13-kirimcepat` atau `rg-k13-kirimcepat-<kota>`) beserta tag `kelompok=K13` dan `matakuliah=komputasi-awan`.
2. **App Service Plan Linux F1** (`asp-k13-kirimcepat[-<kota>]`).
3. **Azure Database for MySQL Flexible Server** (`db-k13-kirimcepat[-<kota>]`, Burstable `Standard_B1ms`, storage minimum 20 GB, MySQL 8.4) + aturan firewall khusus layanan Azure (`0.0.0.0`) + database `kirimcepat` (`utf8mb4`).
4. **Azure Web App** (`web-k13-kirimcepat[-<kota>]`, runtime `PHP|8.4`, HTTPS-only) lengkap dengan Startup Command otomatis untuk memasang konfigurasi Nginx Laravel (`default` jika ada di `/home/site/wwwroot/default`) serta seluruh **App Settings** produksi Laravel (`APP_ENV`, `APP_KEY`, `DB_HOST`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`, `MYSQL_ATTR_SSL_CA=/home/site/wwwroot/certs/azure-mysql-ca-bundle.pem`, dan driver session/cache/queue) yang sudah selaras dengan setup PaaS tim.

> **Keamanan Kredensial:** Tidak ada password database maupun `APP_KEY` yang disimpan di repository. Nilai sensitif dibaca melalui parameter `@secure()` saat eksekusi skrip.

## Prasyarat Izin Azure & Branch
- **Izin level Subscription:** Karena perintah `az deployment sub create` membuat **Resource Group baru**, akun yang menjalankannya membutuhkan peran **Contributor** atau **Owner** pada level **Subscription** (bukan hanya pada Resource Group). Bila Anda hanya memiliki Contributor di `rg-k13-kirimcepat`, minta Cloud Lead memberi akses sementara di level Subscription, jalankan bersama Cloud Lead, atau uji menggunakan subscription Azure for Students Anda sendiri.
- **Branch `main`:** Pastikan branch yang berisi folder `infra/` sudah di-merge ke `main` agar `git clone` di bawah langsung mendapatkan folder `infra/` serta file PaaS tim (`default` dan `certs/azure-mysql-ca-bundle.pem`).

## Cara Menjalankan (Satu Perintah)

Disarankan menjalankan dari **Azure Cloud Shell (Bash)** di Azure Portal karena `az` dan `bicep` sudah terpasang.

### 1. Clone repository di Azure Cloud Shell
```bash
git clone https://github.com/nflfataa/KirimCepat.git
cd KirimCepat
chmod +x infra/deploy.sh infra/destroy.sh
```

### 2. Jalankan satu perintah untuk membuat environment kota baru
Misalnya ekspansi ke cabang **Malang** (`rg-k13-kirimcepat-malang`):
```bash
./infra/deploy.sh malang
```
Skrip akan meminta password admin MySQL secara interaktif (tidak tampil di layar), membuat `APP_KEY` otomatis, lalu mengeksekusi `az deployment sub create` hingga seluruh resource terbentuk.

> Untuk pengguna Windows PowerShell lokal yang sudah terpasang Azure CLI:
> ```powershell
> .\infra\deploy.ps1 -CitySuffix malang
> ```

### 3. Verifikasi & Bukti untuk Laporan
Setelah skrip selesai, jalankan perintah berikut untuk verifikasi dan screenshot:
```bash
# Lihat daftar resource dalam resource group baru
az resource list -g rg-k13-kirimcepat-malang -o table

# Verifikasi App Settings Web App (pastikan DB_HOST, APP_ENV, dll terisi)
az webapp config appsettings list -g rg-k13-kirimcepat-malang -n web-k13-kirimcepat-malang --query "[].name" -o table
```
*(Gunakan `--query "[].name"` saat screenshot agar nilai rahasia seperti `DB_PASSWORD` dan `APP_KEY` tidak bocor di laporan!)*

### 4. Bersihkan Resource Uji Coba (Hemat Kredit)
Setelah screenshot bukti selesai diambil, hapus resource group uji coba ekspansi kota agar tidak memakan kuota/kredit Azure for Students:
```bash
./infra/destroy.sh malang
```

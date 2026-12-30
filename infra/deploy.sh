#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# KirimCepat (K13) - One-Command Infrastructure as Code Deployment
# Membuat Resource Group, App Service Plan (F1), Web App, MySQL Flexible Server
# (B1ms), firewall Azure Services, database 'kirimcepat', dan App Settings.
#
# Contoh pemakaian:
#   ./infra/deploy.sh                 # Buat environment utama (rg-k13-kirimcepat)
#   ./infra/deploy.sh malang          # Ekspansi kota baru (rg-k13-kirimcepat-malang)
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CITY_SUFFIX="${1:-${CITY_SUFFIX:-}}"
LOCATION="${LOCATION:-indonesiacentral}"
GROUP_NUMBER="${GROUP_NUMBER:-13}"
STARTUP_NAME="${STARTUP_NAME:-kirimcepat}"
PHP_RUNTIME="${PHP_RUNTIME:-PHP|8.4}"
MYSQL_VERSION="${MYSQL_VERSION:-8.4}"
DB_ADMIN_USERNAME="${DB_ADMIN_USERNAME:-kirimcepatadmin}"

if ! command -v az >/dev/null 2>&1; then
  echo "Error: Azure CLI (az) tidak ditemukan. Jalankan di Azure Cloud Shell atau install az CLI." >&2
  exit 1
fi

if ! az account show >/dev/null 2>&1; then
  echo "Belum login ke Azure. Menjalankan 'az login'..."
  az login
fi

if [[ -z "${DB_ADMIN_PASSWORD:-}" ]]; then
  read -rsp "Masukkan password admin MySQL (min 8 karakter, kombinasi huruf+angka+simbol): " DB_ADMIN_PASSWORD
  echo
fi

if [[ ${#DB_ADMIN_PASSWORD} -lt 8 ]]; then
  echo "Error: Password database minimal 8 karakter." >&2
  exit 1
fi

if [[ -z "${APP_KEY:-}" ]]; then
  APP_KEY="base64:$(openssl rand -base64 32)"
  echo "APP_KEY otomatis dibuat."
fi

SUFFIX_PART=""
if [[ -n "$CITY_SUFFIX" ]]; then
  CITY_LOWER="$(echo "$CITY_SUFFIX" | tr '[:upper:]' '[:lower:]')"
  SUFFIX_PART="-${CITY_LOWER}"
else
  CITY_LOWER=""
fi

RG_NAME="rg-k${GROUP_NUMBER}-${STARTUP_NAME}${SUFFIX_PART}"
WEB_APP_NAME="web-k${GROUP_NUMBER}-${STARTUP_NAME}${SUFFIX_PART}"
DEPLOYMENT_NAME="k${GROUP_NUMBER}-${STARTUP_NAME}${SUFFIX_PART}-$(date +%Y%m%d%H%M%S)"

echo "================================================================="
echo " Deploying KirimCepat Infrastructure (Bicep)"
echo " Resource Group : ${RG_NAME}"
echo " Location       : ${LOCATION}"
echo "================================================================="

az deployment sub create \
  --name "$DEPLOYMENT_NAME" \
  --location "$LOCATION" \
  --template-file "${SCRIPT_DIR}/main.bicep" \
  --parameters \
    citySuffix="$CITY_LOWER" \
    location="$LOCATION" \
    groupNumber="$GROUP_NUMBER" \
    startupName="$STARTUP_NAME" \
    phpRuntimeVersion="$PHP_RUNTIME" \
    mysqlVersion="$MYSQL_VERSION" \
    dbAdminUsername="$DB_ADMIN_USERNAME" \
    dbAdminPassword="$DB_ADMIN_PASSWORD" \
    appKey="$APP_KEY"

echo ""
echo "=== Daftar Resource yang Terbentuk di ${RG_NAME} ==="
az resource list --resource-group "$RG_NAME" --output table

echo ""
echo "=== Daftar Nama App Settings di ${WEB_APP_NAME} (nilai rahasia disembunyikan) ==="
az webapp config appsettings list --resource-group "$RG_NAME" --name "$WEB_APP_NAME" --query "[].name" --output table

echo ""
echo "=== Ringkasan Output ==="
az deployment sub show --name "$DEPLOYMENT_NAME" --query "properties.outputs" --output json

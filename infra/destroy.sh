#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# KirimCepat (K13) - Hapus Resource Group hasil uji coba / ekspansi kota
# Gunakan setelah pengujian tantangan selesai agar kredit Azure for Students hemat.
#
# Contoh:
#   ./infra/destroy.sh malang    # Menghapus rg-k13-kirimcepat-malang
# =============================================================================

CITY_SUFFIX="${1:-}"
GROUP_NUMBER="${GROUP_NUMBER:-13}"
STARTUP_NAME="${STARTUP_NAME:-kirimcepat}"

if [[ -z "$CITY_SUFFIX" ]]; then
  echo "Demi keamanan, sebutkan suffix kota yang akan dihapus (misal: ./infra/destroy.sh malang)." >&2
  echo "Jika ingin menghapus resource group utama, jalankan langsung: az group delete -n rg-k13-kirimcepat" >&2
  exit 1
fi

CITY_LOWER="$(echo "$CITY_SUFFIX" | tr '[:upper:]' '[:lower:]')"
RG_NAME="rg-k${GROUP_NUMBER}-${STARTUP_NAME}-${CITY_LOWER}"

echo "Menghapus Resource Group: ${RG_NAME} ..."
az group delete --name "$RG_NAME" --yes --no-wait
echo "Permintaan penghapusan ${RG_NAME} telah dikirim (berjalan di background)."

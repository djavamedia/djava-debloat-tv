#!/usr/bin/env bash
# Djava Debloat TV - hidupkan lagi paket dari catatan debloat.
# Pakai: bash tools/restore.sh <IP-STB> [file-catatan]
set -u

IP="${1:-}"
CATATAN="${2:-}"
if [ -z "$IP" ]; then
  echo "Pakai: bash tools/restore.sh <IP-STB> [file-catatan]"
  exit 1
fi
if [ -z "$CATATAN" ]; then
  CATATAN=$(ls -t backup/dinonaktifkan-*.txt 2>/dev/null | head -1)
fi
if [ -z "$CATATAN" ] || [ ! -f "$CATATAN" ]; then
  echo "File catatan tidak ditemukan. Jalankan debloat dulu atau tunjuk file-nya."
  exit 1
fi
command -v adb >/dev/null || { echo "adb tidak ditemukan. Pasang platform-tools dulu."; exit 1; }

echo "Menyambung ke $IP:5555 ..."
adb connect "$IP:5555"
adb -s "$IP:5555" wait-for-device
echo "Menghidupkan lagi dari $CATATAN ..."
while IFS= read -r pkg || [ -n "$pkg" ]; do
  pkg=$(echo "$pkg" | tr -d ' \t\r')
  [ -z "$pkg" ] && continue
  adb -s "$IP:5555" shell pm enable "$pkg" >/dev/null && echo "  hidup lagi: $pkg" || echo "  gagal: $pkg"
done < "$CATATAN"
echo "Restore selesai. Restart STB bila home belum berubah."

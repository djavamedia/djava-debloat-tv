#!/usr/bin/env bash
# Djava Debloat TV - debloat STB Android TV lewat ADB Wi-Fi.
# Hanya pm disable-user (bukan uninstall), backup dulu, tanya konfirmasi.
# Pakai: bash tools/debloat.sh <IP-STB> [file-daftar]
set -u

IP="${1:-}"
LIST="${2:-lists/android-tv-umum.txt}"
if [ -z "$IP" ]; then
  echo "Pakai: bash tools/debloat.sh <IP-STB> [file-daftar]"
  echo "Contoh: bash tools/debloat.sh 192.168.1.50 lists/b860h.txt"
  exit 1
fi
if [ ! -f "$LIST" ]; then echo "File daftar tidak ada: $LIST"; exit 1; fi
command -v adb >/dev/null || { echo "adb tidak ditemukan. Pasang platform-tools dulu."; exit 1; }

# Paket yang tidak boleh disentuh walau ada di daftar buatan sendiri.
# Play Store (com.android.vending) sengaja TIDAK dilindungi: ikut off saat debloat.
# Play Services (com.google.android.gms) tetap dilindungi, banyak aplikasi bergantung padanya.
DILARANG="com.android.launcher com.android.launcher3 com.google.android.tvlauncher com.google.android.apps.tv.launcherx com.android.inputmethod.latin com.google.android.inputmethod.latin com.google.android.gms com.android.settings com.android.systemui android"

echo "Menyambung ke $IP:5555 ..."
adb connect "$IP:5555"
adb -s "$IP:5555" wait-for-device
MODEL=$(adb -s "$IP:5555" shell getprop ro.product.model | tr -d '\r')
echo "Tersambung: $MODEL"

STAMP=$(date +%Y%m%d-%H%M%S)
mkdir -p backup
BACKUP="backup/backup-$STAMP.txt"
CATATAN="backup/dinonaktifkan-$STAMP.txt"
{
  echo "# Djava Debloat TV backup $STAMP"
  echo "# Perangkat: $MODEL ($IP)"
  echo "# Daftar paket:"
  adb -s "$IP:5555" shell pm list packages | tr -d '\r' | sort
  echo "# Setting:"
  adb -s "$IP:5555" shell settings list global | tr -d '\r'
} > "$BACKUP"
echo "Backup tersimpan: $BACKUP"

TERPASANG=$(adb -s "$IP:5555" shell pm list packages | tr -d '\r' | sed 's/^package://')
: > "$CATATAN"
JUMLAH=0
while IFS= read -r baris || [ -n "$baris" ]; do
  pkg=$(echo "$baris" | sed 's/#.*//' | tr -d ' \t\r')
  [ -z "$pkg" ] && continue
  case " $DILARANG " in *" $pkg "*) echo "Lewati (dilindungi): $pkg"; continue;; esac
  echo "$TERPASANG" | grep -qx "$pkg" || { echo "Tidak ada, lewati: $pkg"; continue; }
  printf "Nonaktifkan %s? [y/N] " "$pkg"
  read -r jawab </dev/tty
  case "$jawab" in
    y|Y)
      if adb -s "$IP:5555" shell pm disable-user --user 0 "$pkg" | grep -q "disabled"; then
        echo "$pkg" >> "$CATATAN"; JUMLAH=$((JUMLAH+1)); echo "  nonaktif: $pkg"
      else
        echo "  gagal: $pkg"
      fi
      ;;
    *) echo "  dilewati: $pkg";;
  esac
done < "$LIST"

echo "Selesai. $JUMLAH paket dinonaktifkan, tercatat di $CATATAN"
echo "Untuk menghidupkan lagi: bash tools/restore.sh $IP"

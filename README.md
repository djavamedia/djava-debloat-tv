# Djava Debloat TV

Bersihkan STB Android TV dari aplikasi bawaan yang tidak dipakai — lewat ADB Wi-Fi, **tanpa root, tanpa kabel, tanpa uninstall**.

Script di repo ini hanya menonaktifkan aplikasi (`pm disable-user`), bukan menghapusnya. Semua yang dinonaktifkan dicatat, dan bisa dihidupkan lagi dengan satu perintah restore. Sebelum apa pun diubah, script membuat backup daftar paket dan setting perangkat.

Oleh [Djava Media](https://www.djavamedia.my.id) — servis STB, parabola, CCTV, dan WiFi di Ambarawa, Salatiga, dan Boyolali.

## Perangkat yang didukung

- **ZTE B860H** (Android 6 / OS 9)
- **Fiberhome HG680-P** (Android 6 / OS 9)
- **ZTE B760H** (Android 7)
- Android TV / Google TV umum yang punya ADB debugging

STB operator biasanya membawa aplikasi bawaan provider, layanan iklan, dan aplikasi Google yang tidak pernah dibuka di TV. Menonaktifkannya membuat home lebih ringan dan ruang lega, tanpa menyentuh sistem inti.

## Cara kerja

1. **Backup** — daftar semua paket terpasang dan setting penting disimpan ke file bertanggal di folder `backup/`.
2. **Cek** — script membaca daftar paket kandidat dari `lists/` sesuai perangkat, lalu hanya menampilkan paket yang benar-benar ada di STB kamu.
3. **Konfirmasi** — tidak ada yang dinonaktifkan sebelum kamu menjawab `y`.
4. **Disable** — paket dinonaktifkan satu per satu; yang berhasil dicatat ke file restore.
5. **Restore** — kapan pun, jalankan restore untuk menghidupkan kembali semuanya.

Yang **tidak pernah** disentuh script: launcher/home bawaan, keyboard (IME), Play Services, Setelan, SystemUI, dan paket sistem inti. Menonaktifkan itu bisa membuat STB tidak bisa dipakai.

**Google Play Store ikut off.** Daftar paket memuat `com.android.vending`, jadi saat debloat Play Store ikut dinonaktifkan (tetap ditanya konfirmasi dulu seperti paket lain). Selama Play Store off, aplikasi tidak bisa di-update dari Play Store dan ikonnya hilang dari home — pasang/update aplikasi lewat Djava Store atau file APK. Play Services (`com.google.android.gms`) sengaja **tetap dilindungi dan tidak ikut off**, karena banyak aplikasi bergantung padanya; menonaktifkannya bisa membuat aplikasi lain error.

## Persiapan

### 1. Aktifkan ADB debugging di STB

1. Buka **Setelan → Tentang** (About), tekan **Build / Nomor bentukan** 7 kali sampai mode pengembang aktif.
2. Kembali ke **Setelan → Opsi pengembang**, nyalakan **USB debugging**. Bila ada **ADB debugging / Debugging jaringan**, nyalakan juga.
3. Catat IP STB: **Setelan → Jaringan** (contoh `192.168.1.50`). STB dan komputer/HP harus satu Wi-Fi.

### 2. Siapkan ADB di komputer

- Windows: unduh [platform-tools](https://developer.android.com/tools/releases/platform-tools), ekstrak, letakkan `adb.exe` sefolder dengan script atau tambahkan ke PATH.
- Linux/macOS: pasang `adb` dari package manager (`sudo apt install adb` / `brew install android-platform-tools`).

## Cara pakai

Windows (klik dua kali atau dari CMD):

```bat
tools\debloat.bat 192.168.1.50 lists\b860h.txt
```

Linux / macOS:

```bash
bash tools/debloat.sh 192.168.1.50 lists/b860h.txt
```

Pertama kali tersambung, STB menampilkan permintaan izin ADB — pilih **Izinkan / Allow** di TV (centang "selalu izinkan" bila ada).

Tanpa argumen daftar, script memakai `lists/android-tv-umum.txt`.

## Restore

```bat
tools\restore.bat 192.168.1.50
```

```bash
bash tools/restore.sh 192.168.1.50
```

Restore menghidupkan kembali semua paket yang tercatat di file backup terakhir, termasuk Play Store. Kamu juga bisa menunjuk file catatan tertentu sebagai argumen kedua. Mau menghidupkan Play Store saja tanpa restore semuanya:

```bash
adb connect 192.168.1.50:5555
adb shell pm enable com.android.vending
```

## Daftar paket

| File | Untuk |
|---|---|
| `lists/b860h.txt` | ZTE B860H |
| `lists/hg680p.txt` | Fiberhome HG680-P |
| `lists/b760h.txt` | ZTE B760H |
| `lists/android-tv-umum.txt` | Android TV / Google TV umum |

Satu baris satu paket. Baris diawali `#` adalah komentar. Paket bertanda `# perlu cek` artinya belum terverifikasi aman di semua varian firmware — script tetap menanyakannya, putuskan sendiri. Paket yang tidak ada di STB dilewati otomatis.

## Pakai asisten AI

Tidak mau menjalankan script manual? Buka repo ini di asisten AI coding (Claude Code, Codex, Gemini CLI, dan sejenisnya), lalu tempel isi [PROMPT.md](PROMPT.md) dan isi model STB + IP-nya. Asisten akan backup, mengecek paket, meminta konfirmasimu, baru menonaktifkan.

## Peringatan

- **Backup dulu.** Script sudah melakukannya otomatis; jangan hapus folder `backup/` sebelum kamu yakin hasilnya enak dipakai.
- Disable bukan uninstall: aplikasi bisa dihidupkan lagi kapan pun, termasuk setelah update firmware sebagian paket bisa aktif kembali sendiri — jalankan script lagi bila perlu.
- Jangan menonaktifkan launcher, keyboard, Play Services, atau layanan Google inti dari daftar buatan sendiri. Repo ini sengaja tidak memasukkannya (Play Store satu-satunya pengecualian, dan itu bisa dihidupkan lagi lewat restore).
- Lakukan atas risiko sendiri. Bila ragu pada satu paket, jawab `n` saat ditanya.

## Djava Store

Setelah STB bersih, pasang aplikasi TV dari katalog Djava Store: https://s.id/djava-store — atau buka versi webnya di https://djava-store-web.djavamedia.workers.dev

## Kontak

- Blog: https://www.djavamedia.my.id
- WhatsApp: 0857 1216 1029

## Lisensi

MIT — lihat [LICENSE](LICENSE).

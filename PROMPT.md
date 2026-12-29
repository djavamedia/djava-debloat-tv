# Prompt asisten AI — Djava Debloat TV

Tempel prompt di bawah ini ke asisten AI coding kamu (Claude Code, Codex, Gemini CLI, dan sejenisnya) setelah membuka folder repo ini, lalu ganti bagian dalam kurung siku.

---

Kamu membantu saya membersihkan STB Android TV lewat ADB Wi-Fi, memakai repo Djava Debloat TV ini.

- Model STB: [B860H / HG680-P / B760H / model lain]
- IP STB: [192.168.1.50]
- Komputer dan STB sudah satu Wi-Fi, ADB debugging di STB sudah menyala.

Kerjakan berurutan, jangan melompat:

1. **Sambung** — `adb connect <IP>:5555`, pastikan perangkat terdeteksi dan modelnya sesuai. Bila STB meminta izin ADB, berhenti dan minta saya menekan Izinkan di TV.
2. **Backup dulu** — simpan daftar semua paket (`pm list packages`) dan setting global ke file bertanggal di folder `backup/`. Jangan mengubah apa pun sebelum backup tersimpan.
3. **Cek paket** — baca daftar kandidat di `lists/` yang sesuai model STB saya. Cocokkan dengan paket yang benar-benar terpasang. Tampilkan tabelnya: nama paket dan perkiraan fungsinya.
4. **Minta konfirmasi saya** — tanyakan paket mana saja yang boleh dinonaktifkan. Jangan menonaktifkan apa pun sebelum saya menjawab. Paket bertanda `# perlu cek` harus kamu tanyakan terpisah dengan penjelasan risikonya.
5. **Disable** — hanya `pm disable-user --user 0 <paket>`, tidak pernah uninstall. Catat setiap paket yang berhasil dinonaktifkan ke file `backup/dinonaktifkan-<tanggal>.txt`.
6. **Jangan pernah sentuh** launcher/home, keyboard (IME), Play Services, Setelan, SystemUI, atau paket sistem inti, walau saya memintanya tanpa sadar — ingatkan saya dulu. Google Play Store (com.android.vending) memang ikut dinonaktifkan sesuai daftar, dengan konfirmasi seperti paket lain.
7. **Verifikasi** — setelah selesai, minta saya memeriksa home TV: aplikasi yang dipakai masih jalan, remote normal, tidak ada layar kosong. Laporkan ringkasan: berapa paket dinonaktifkan, file backup dan catatannya di mana.
8. **Restore bila bermasalah** — bila ada yang tidak beres, hidupkan lagi paket dari file catatan dengan `pm enable <paket>` (atau jalankan `tools/restore.sh` / `tools\restore.bat`), lalu verifikasi ulang bersama saya.

Bahasa laporan: Indonesia, singkat dan jelas.

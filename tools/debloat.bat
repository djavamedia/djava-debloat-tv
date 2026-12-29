@echo off
rem Djava Debloat TV - debloat STB Android TV lewat ADB Wi-Fi.
rem Hanya pm disable-user (bukan uninstall), backup dulu, tanya konfirmasi.
rem Pakai: tools\debloat.bat <IP-STB> [file-daftar]
setlocal enabledelayedexpansion

set IP=%~1
set LIST=%~2
if "%IP%"=="" (
  echo Pakai: tools\debloat.bat ^<IP-STB^> [file-daftar]
  echo Contoh: tools\debloat.bat 192.168.1.50 lists\b860h.txt
  exit /b 1
)
if "%LIST%"=="" set LIST=lists\android-tv-umum.txt
if not exist "%LIST%" (echo File daftar tidak ada: %LIST% & exit /b 1)
where adb >nul 2>nul || (echo adb tidak ditemukan. Pasang platform-tools dulu. & exit /b 1)

rem Paket yang tidak boleh disentuh walau ada di daftar buatan sendiri.
rem Play Store (com.android.vending) sengaja TIDAK dilindungi: ikut off saat debloat.
rem Play Services (com.google.android.gms) tetap dilindungi, banyak aplikasi bergantung padanya.
set DILARANG= com.android.launcher com.android.launcher3 com.google.android.tvlauncher com.google.android.apps.tv.launcherx com.android.inputmethod.latin com.google.android.inputmethod.latin com.google.android.gms com.android.settings com.android.systemui android

echo Menyambung ke %IP%:5555 ...
adb connect %IP%:5555
adb -s %IP%:5555 wait-for-device
for /f "delims=" %%m in ('adb -s %IP%:5555 shell getprop ro.product.model') do set MODEL=%%m
echo Tersambung: %MODEL%

if not exist backup mkdir backup
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set STAMP=%%t
set BACKUP=backup\backup-%STAMP%.txt
set CATATAN=backup\dinonaktifkan-%STAMP%.txt
echo # Djava Debloat TV backup %STAMP% > "%BACKUP%"
echo # Perangkat: %MODEL% (%IP%) >> "%BACKUP%"
echo # Daftar paket: >> "%BACKUP%"
adb -s %IP%:5555 shell pm list packages >> "%BACKUP%"
echo # Setting: >> "%BACKUP%"
adb -s %IP%:5555 shell settings list global >> "%BACKUP%"
echo Backup tersimpan: %BACKUP%

adb -s %IP%:5555 shell pm list packages > "%TEMP%\djava-paket.txt"
type nul > "%CATATAN%"
set JUMLAH=0
for /f "usebackq eol=# tokens=1" %%p in ("%LIST%") do (
  set PKG=%%p
  echo !DILARANG! | findstr /c:" !PKG! " >nul && (
    echo Lewati ^(dilindungi^): !PKG!
  ) || (
    findstr /x /c:"package:!PKG!" "%TEMP%\djava-paket.txt" >nul && (
      set /p JAWAB=Nonaktifkan !PKG!? [y/N]
      if /i "!JAWAB!"=="y" (
        adb -s %IP%:5555 shell pm disable-user --user 0 !PKG! | findstr /i "disabled" >nul && (
          echo !PKG!>>"%CATATAN%"
          set /a JUMLAH+=1
          echo   nonaktif: !PKG!
        ) || echo   gagal: !PKG!
      ) else echo   dilewati: !PKG!
    ) || echo Tidak ada, lewati: !PKG!
  )
)

echo Selesai. %JUMLAH% paket dinonaktifkan, tercatat di %CATATAN%
echo Untuk menghidupkan lagi: tools\restore.bat %IP%
endlocal

@echo off
rem Djava Debloat TV - hidupkan lagi paket dari catatan debloat.
rem Pakai: tools\restore.bat <IP-STB> [file-catatan]
setlocal enabledelayedexpansion

set IP=%~1
set CATATAN=%~2
if "%IP%"=="" (
  echo Pakai: tools\restore.bat ^<IP-STB^> [file-catatan]
  exit /b 1
)
if "%CATATAN%"=="" (
  for /f "delims=" %%f in ('dir /b /o-d backup\dinonaktifkan-*.txt 2^>nul') do (
    if not defined CATATAN set CATATAN=backup\%%f
  )
)
if not exist "%CATATAN%" (
  echo File catatan tidak ditemukan. Jalankan debloat dulu atau tunjuk file-nya.
  exit /b 1
)
where adb >nul 2>nul || (echo adb tidak ditemukan. Pasang platform-tools dulu. & exit /b 1)

echo Menyambung ke %IP%:5555 ...
adb connect %IP%:5555
adb -s %IP%:5555 wait-for-device
echo Menghidupkan lagi dari %CATATAN% ...
for /f "usebackq tokens=1" %%p in ("%CATATAN%") do (
  adb -s %IP%:5555 shell pm enable %%p >nul && echo   hidup lagi: %%p || echo   gagal: %%p
)
echo Restore selesai. Restart STB bila home belum berubah.
endlocal

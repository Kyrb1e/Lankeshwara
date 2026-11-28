@echo off
setlocal
REM ============================================================
REM  Build Lankeshwara.exe (statis, NNUE ter-embed) di Windows.
REM  Cukup klik dua kali file ini. Hasil: engine\Lankeshwara.exe
REM  Pilihan CPU lama (tanpa AVX2/BMI2):  build_windows.bat popcnt
REM ============================================================

set ARCHOPT=%1
if "%ARCHOPT%"=="" set ARCHOPT=avx2

set MSYS=C:\msys64
if not exist "%MSYS%\usr\bin\bash.exe" (
  echo [1/3] MSYS2 belum terpasang. Mencoba memasang lewat winget...
  winget install --id MSYS2.MSYS2 -e --accept-package-agreements --accept-source-agreements
)
if not exist "%MSYS%\usr\bin\bash.exe" (
  echo.
  echo GAGAL: MSYS2 tidak ditemukan di %MSYS%.
  echo Pasang manual dari https://www.msys2.org lalu jalankan ulang file ini.
  pause
  exit /b 1
)

set MSYSTEM=MINGW64
set CHERE_INVOKING=1
cd /d "%~dp0engine"

echo [2/3] Memasang compiler (gcc) dan make...
"%MSYS%\usr\bin\bash.exe" -lc "pacman -S --noconfirm --needed mingw-w64-x86_64-gcc make"
if errorlevel 1 goto fail

echo [3/3] Mengompilasi Lankeshwara (ARCH=%ARCHOPT%)...
"%MSYS%\usr\bin\bash.exe" -lc "make clean && make ARCH=%ARCHOPT%"
if errorlevel 1 goto fail

if not exist "%~dp0engine\Lankeshwara.exe" goto fail
echo.
echo SELESAI: %~dp0engine\Lankeshwara.exe
echo Daftarkan file itu di Arena: Engines ^> Install New Engine ^> tipe UCI.
pause
exit /b 0

:fail
echo.
echo BUILD GAGAL. Salin 20 baris terakhir di atas dan kirimkan untuk diperiksa.
pause
exit /b 1

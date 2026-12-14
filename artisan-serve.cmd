@echo off
setlocal EnableDelayedExpansion
title Artisan Serve - Laravel Launcher

:: Berpindah ke folder target yang diklik kanan
if not "%~1"=="" (
    cd /d "%~1"
)

echo.
echo  ==============================================================
echo    Laravel Artisan Development Server Launcher
echo  ==============================================================
echo  Direktori: %CD%
echo.

:: 1. Validasi keberadaan file artisan
if not exist "artisan" (
    echo  ==============================================================
    echo  [ERROR] BUKAN FOLDER PROJECT LARAVEL!
    echo  ==============================================================
    echo  File 'artisan' tidak ditemukan di folder ini:
    echo  "%CD%"
    echo.
    echo  Tombol 'Artisan Serve' hanya dapat digunakan pada folder project
    echo  Laravel yang memiliki file 'artisan'.
    echo  ==============================================================
    echo.
    pause
    exit /b 1
)

:: 2. Periksa apakah dependensi composer sudah diinstall (folder vendor)
if not exist "vendor" (
    echo  [INFO] Folder 'vendor' belum ditemukan.
    echo  Menjalankan instalasi dependensi otomatis: composer install...
    echo  --------------------------------------------------------------
    call composer install
    if errorlevel 1 (
        echo.
        echo  [ERROR] Gagal menjalankan composer install!
        echo  Silakan periksa pesan kesalahan di atas.
        echo.
        pause
        exit /b 1
    )
    echo.
)

:: 3. Periksa keberadaan file konfigurasi .env
if not exist ".env" (
    echo  --------------------------------------------------------------
    echo  [PERINGATAN] File konfigurasi '.env' belum ditemukan!
    if exist ".env.example" (
        echo  File '.env.example' terdeteksi di folder ini.
        echo  Jangan lupa untuk menyalin '.env.example' menjadi '.env' dan
        echo  menjalankan 'php artisan key:generate' jika diperlukan.
    ) else (
        echo  Pastikan file konfigurasi '.env' telah disiapkan agar
        echo  aplikasi Laravel dapat berjalan normal.
    )
    echo  --------------------------------------------------------------
    echo.
)

:: 4. Cari port yang tersedia mulai dari 8000
set "PORT=8000"
:find_port
netstat -an | findstr /R /C:"^ *TCP *127\.0\.0\.1:!PORT! " /C:"^ *TCP *0\.0\.0\.0:!PORT! " /C:"^ *TCP *\[::\]:!PORT! " /C:"^ *TCP *\[::1\]:!PORT! " >nul 2>&1
if %errorlevel% equ 0 (
    set /a PORT+=1
    if !PORT! leq 8999 goto :find_port
)

:: 5. Jalankan development server Laravel
title Artisan Serve [http://127.0.0.1:!PORT!] - Laravel Launcher
echo  Menjalankan Laravel Development Server...
if not "!PORT!"=="8000" (
    echo  [INFO] Port 8000 sedang digunakan. Beralih otomatis ke port !PORT!.
)
echo  --------------------------------------------------------------
echo  Perintah : php artisan serve --port=!PORT!
echo  URL      : http://127.0.0.1:!PORT!
echo  --------------------------------------------------------------
echo.
call php artisan serve --port=!PORT!

if %errorlevel% neq 0 (
    echo.
    echo  ==============================================================
    echo  [INFO] Server telah dihentikan atau terjadi error di atas.
    echo  ==============================================================
    echo.
    pause
)

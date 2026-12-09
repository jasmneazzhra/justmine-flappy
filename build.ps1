# Membuat versi .exe yang bisa dikirim ke teman (tanpa perlu install LOVE).
# Cara pakai (di PowerShell, dari folder ini):
#     powershell -ExecutionPolicy Bypass -File build.ps1
# Hasil: folder dist\FlappyLua  -> kirim satu folder itu (misalnya di-zip).

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = $PSScriptRoot
$love = "C:\Program Files\LOVE"
$dist = Join-Path $root "dist\FlappyLua"
$tmp  = Join-Path $env:TEMP "flappylua_build"
$zip  = Join-Path $env:TEMP "flappylua.love"

foreach ($p in @($tmp, $dist, $zip)) { if (Test-Path $p) { Remove-Item $p -Recurse -Force } }
New-Item -ItemType Directory -Force $tmp, $dist | Out-Null

# 1. Kumpulkan file game (kode + assets)
Copy-Item (Join-Path $root "*.lua") $tmp
Copy-Item (Join-Path $root "assets") $tmp -Recurse

# 2. Bungkus jadi file .love (zip)
[System.IO.Compression.ZipFile]::CreateFromDirectory($tmp, $zip)

# 3. Gabungkan love.exe + game.love = FlappyLua.exe
$exe = Join-Path $dist "FlappyLua.exe"
cmd /c copy /b "`"$love\love.exe`"+`"$zip`"" "`"$exe`"" | Out-Null

# 4. File pendukung dari LOVE
Copy-Item "$love\*.dll" $dist
Copy-Item "$love\license.txt" (Join-Path $dist "LOVE-license.txt")
Copy-Item (Join-Path $root "assets\PressStart2P-OFL.txt") $dist

Remove-Item $tmp -Recurse -Force
Remove-Item $zip -Force
Write-Host "Selesai! Game ada di: $dist"

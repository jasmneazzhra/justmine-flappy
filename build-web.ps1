# Membuat versi web (untuk Vercel) dengan love.js.
# Cara pakai (di PowerShell, dari folder ini):
#     powershell -ExecutionPolicy Bypass -File build-web.ps1
# Hasil: folder web\  (index.html + love.js + game.data). Push ke GitHub, Vercel otomatis update.
# Butuh Node.js (npx).

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = $PSScriptRoot
$web  = Join-Path $root "web"
$tmp  = Join-Path $env:TEMP "flappylua_web"
$game = Join-Path $env:TEMP "flappylua_web.love"

foreach ($p in @($tmp, $web, $game)) { if (Test-Path $p) { Remove-Item $p -Recurse -Force } }
New-Item -ItemType Directory -Force $tmp | Out-Null

# 1. Kumpulkan file game (kode + assets) dan bungkus jadi .love
Copy-Item (Join-Path $root "*.lua") $tmp
Copy-Item (Join-Path $root "assets") $tmp -Recurse
[System.IO.Compression.ZipFile]::CreateFromDirectory($tmp, $game)

# 2. Pasang love.js (sekali saja) lalu jalankan lewat node.
#    (Jangan pakai "npx love.js": di Windows nama berakhiran .js dibuka oleh Windows Script Host, bukan Node.)
$tools = Join-Path $env:TEMP "flappylua_lovejs"
$lovejs = Join-Path $tools "node_modules\love.js\index.js"
if (-not (Test-Path $lovejs)) {
	New-Item -ItemType Directory -Force $tools | Out-Null
	npm install --prefix $tools --silent love.js@11.4.1
	if ($LASTEXITCODE -ne 0) { throw "gagal memasang love.js" }
}

# -c = mode kompatibel, jalan di semua browser tanpa header khusus
node $lovejs -c -t "FlappyLua" -m 67108864 $game $web
if ($LASTEXITCODE -ne 0 -or -not (Test-Path (Join-Path $web "index.html"))) { throw "love.js gagal" }

# 3. Pasang tampilan halaman sendiri (web-template) menggantikan tampilan bawaan love.js
Copy-Item (Join-Path $root "web-template\*") $web -Force
Copy-Item (Join-Path $root "assets\PressStart2P-Regular.ttf") $web
Remove-Item (Join-Path $web "theme") -Recurse -Force

Remove-Item $tmp -Recurse -Force
Remove-Item $game -Force
Write-Host "Selesai! Versi web ada di: $web"

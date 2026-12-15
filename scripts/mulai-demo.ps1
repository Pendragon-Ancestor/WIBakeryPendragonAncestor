# WIB Bakery — launcher demo LAN (sekali klik dari MULAI_DEMO.bat)
# Nyalakan emulator Firebase -> tunggu siap -> seed -> cetak URL HP.
# Portabel: Java dicari dari PATH dulu, fallback ke JBR Android Studio.
$ErrorActionPreference = 'Continue'
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    $jbr = 'C:\Program Files\Android\Android Studio\jbr'
    if (Test-Path "$jbr\bin\java.exe") {
        $env:JAVA_HOME = $jbr
        $env:PATH = "$jbr\bin;$env:PATH"
    }
}
if (-not (Get-Command firebase -ErrorAction SilentlyContinue)) {
    Write-Host 'firebase-tools belum terpasang. Jalankan sekali:  npm install -g firebase-tools'
    pause; exit 1
}

$emuCmd = 'firebase emulators:start --only firestore,auth,hosting,ui'
if ($env:JAVA_HOME) { $emuCmd = "`$env:JAVA_HOME='$env:JAVA_HOME'; `$env:PATH=`$env:JAVA_HOME+'\bin;'+`$env:PATH; $emuCmd" }

Write-Host 'Menyalakan emulator Firebase (jendela baru, biarkan terbuka)...'
Start-Process powershell -ArgumentList '-NoExit', '-Command', $emuCmd

Write-Host 'Menunggu emulator siap...'
$ready = $false
for ($i = 0; $i -lt 45; $i++) {
    try {
        if ((Invoke-WebRequest 'http://127.0.0.1:5000/' -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200) {
            $ready = $true; break
        }
    } catch {}
    Start-Sleep -Seconds 2
}
if (-not $ready) { Write-Host 'Emulator belum siap. Tunggu tulisan All emulators ready! lalu jalankan seed manual:'; Write-Host '  node scripts\seed_firebase_emulator.mjs'; pause; exit 1 }

Write-Host 'Seed data demo...'
node scripts\seed_firebase_emulator.mjs

$ip = (Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.|172\.)' } |
    Select-Object -First 1).IPAddress
Write-Host ''
Write-Host "Buka di HP (Wi-Fi sama dengan laptop): http://${ip}:5000"
Write-Host 'Akun: fanduy@gmail.com / customer123  |  admin@wibbakery.com / admin123'
Write-Host 'Berhenti: tutup jendela emulator.'
pause

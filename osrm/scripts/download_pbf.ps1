# Unduh ekstrak OpenStreetMap dari Geofabrik dan verifikasi MD5-nya.
# Data berlisensi ODbL 1.0: tampilkan "(c) OpenStreetMap contributors" pada peta/rute publik.
$ErrorActionPreference = 'Stop'

$Region = if ($env:REGION) { $env:REGION } else { 'asia/indonesia' }
$DataDir = if ($env:DATA_DIR) { $env:DATA_DIR } else { Join-Path $PSScriptRoot '..\data' }
if ([string]::IsNullOrWhiteSpace($DataDir)) { throw 'DATA_DIR kosong' }
$Name = (Split-Path $Region -Leaf) + '-latest.osm.pbf'
$Url = "https://download.geofabrik.de/$Region-latest.osm.pbf"

New-Item -ItemType Directory -Path $DataDir -Force | Out-Null
$DataDir = (Resolve-Path -LiteralPath $DataDir).Path
$Target = Join-Path $DataDir $Name

Write-Host "Mengunduh $Url ke $DataDir"
# curl.exe bawaan Windows 10+; -C - melanjutkan unduhan yang terputus
& curl.exe -fL --retry 3 -C - -o $Target $Url
if ($LASTEXITCODE -ne 0) { throw "Unduhan gagal ($LASTEXITCODE)" }
& curl.exe -fsSL -o "$Target.md5" "$Url.md5"
if ($LASTEXITCODE -ne 0) { throw "Unduhan MD5 gagal ($LASTEXITCODE)" }

$Expected = ((Get-Content -LiteralPath "$Target.md5" -TotalCount 1) -split '\s+')[0].ToLowerInvariant()
$Actual = (Get-FileHash -LiteralPath $Target -Algorithm MD5).Hash.ToLowerInvariant()
if ($Expected -ne $Actual) { throw "MD5 tidak cocok: $Actual != $Expected" }
Write-Host "${Name}: OK"

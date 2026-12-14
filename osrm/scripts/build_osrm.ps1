# Build data OSRM (algoritma MLD) dari file .osm.pbf memakai Docker Desktop.
# Butuh RAM bebas +-12-16 GB untuk Indonesia. Container dihapus otomatis (--rm).
$ErrorActionPreference = 'Stop'

$DataDir = if ($env:DATA_DIR) { $env:DATA_DIR } else { Join-Path $PSScriptRoot '..\data' }
if (-not (Test-Path -LiteralPath $DataDir -PathType Container)) { throw "Folder data tidak ada: $DataDir. Jalankan download_pbf.ps1 dulu." }
$DataDir = (Resolve-Path -LiteralPath $DataDir).Path
$Pbf = if ($env:PBF) { $env:PBF } else { 'indonesia-latest.osm.pbf' }
$OsrmProfile = if ($env:OSRM_PROFILE) { $env:OSRM_PROFILE } else { 'car' }
$Image = if ($env:OSRM_IMAGE) { $env:OSRM_IMAGE } else { 'osrm/osrm-backend:latest' }
$Base = $Pbf -replace '\.osm\.pbf$', ''

if (-not (Test-Path -LiteralPath (Join-Path $DataDir $Pbf) -PathType Leaf)) { throw "Tidak ada $Pbf di $DataDir" }

function Invoke-Osrm([string[]]$OsrmArgs) {
    & docker run --rm -t -v "${DataDir}:/data" $Image @OsrmArgs
    if ($LASTEXITCODE -ne 0) { throw "Langkah gagal: $($OsrmArgs[0]) ($LASTEXITCODE)" }
}

Write-Host "[1/3] osrm-extract (profil $OsrmProfile)"
Invoke-Osrm @('osrm-extract', '-p', "/opt/$OsrmProfile.lua", "/data/$Pbf")
Write-Host '[2/3] osrm-partition'
Invoke-Osrm @('osrm-partition', "/data/$Base.osrm")
Write-Host '[3/3] osrm-customize'
Invoke-Osrm @('osrm-customize', "/data/$Base.osrm")

Write-Host "Selesai. Jalankan: `$env:OSRM_FILE='$Base.osrm'; docker compose -f osrm/docker-compose.yml up -d"

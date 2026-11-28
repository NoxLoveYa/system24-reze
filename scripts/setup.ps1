# system24-reze setup for Vencord on Windows.
# Copies the theme into Vencord's themes folder and builds the animated wallpaper there.
# Usage (from the repo folder):  powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
# Options:
#   -ThemesDir <path>   Vencord themes folder (default: %APPDATA%\Vencord\themes)
#   -SkipWallpaper      only copy the theme file
#   -Still              also make a still JPG (reze-bg.jpg) from the first frame

param(
    [string]$ThemesDir = "$env:APPDATA\Vencord\themes",
    [switch]$SkipWallpaper,
    [switch]$Still
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$videoUrl = "https://media.wallpaperengine.space/wallpapers/v1/reze-under-cherry-blossoms-chainsaw-man.mp4"

if (-not (Test-Path $ThemesDir)) {
    throw "Vencord themes folder not found: $ThemesDir. Install Vencord first, or pass -ThemesDir."
}

Copy-Item "$repo\system24-reze.theme.css" "$ThemesDir\system24-reze.theme.css" -Force
Write-Host "Theme copied to $ThemesDir\system24-reze.theme.css"

if ($SkipWallpaper) { return }

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg is not on PATH. Install it (winget install Gyan.FFmpeg), open a new terminal, and run this again."
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) "system24-reze-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $mp4 = Join-Path $tmp "reze.mp4"
    Write-Host "Downloading wallpaper clip..."
    Invoke-WebRequest $videoUrl -OutFile $mp4 -UseBasicParsing

    $webp = Join-Path $ThemesDir "reze-bg-anim.webp"
    Write-Host "Converting to a 1080p animated WebP (takes a few minutes)..."
    & ffmpeg -hide_banner -loglevel error -y -i $mp4 -vf "fps=24,scale=1920:1080:flags=lanczos" -an `
        -c:v libwebp_anim -lossless 0 -q:v 60 -compression_level 4 -loop 0 $webp
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed to make $webp" }
    Write-Host ("Wallpaper saved: {0} ({1:N1} MB)" -f $webp, ((Get-Item $webp).Length / 1MB))

    if ($Still) {
        $jpg = Join-Path $ThemesDir "reze-bg.jpg"
        & ffmpeg -hide_banner -loglevel error -y -i $mp4 -frames:v 1 -q:v 3 $jpg
        if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed to make $jpg" }
        Write-Host "Still saved: $jpg"
    }
}
finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Done. In Discord: Vencord Settings > Themes > enable system24-reze, then press Ctrl+R."

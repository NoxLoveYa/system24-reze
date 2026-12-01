# system24-reze setup for Vencord on Windows.
# Copies the theme into Vencord's themes folder and builds the animated wallpaper there.
# Usage (from the repo folder):  powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
# Options:
#   -Wallpaper <name>   reze-alt (default, used by the theme: a still from the local SpoTUI video), reze, miku, or all
#   -ThemesDir <path>   Vencord themes folder (default: %APPDATA%\Vencord\themes)
#   -SkipWallpaper      only copy the theme file

param(
    [ValidateSet("miku", "reze", "reze-alt", "all")]
    [string]$Wallpaper = "reze-alt",
    [string]$ThemesDir = "$env:APPDATA\Vencord\themes",
    [switch]$SkipWallpaper
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot

# name -> source clip and output size. Neither clip is stored in this repo: they're downloaded on each computer.
$sources = @{
    # Miku: the full 4K/60fps original from moewalls (31 s, ~150 MB download). Fallback: their 720p preview (15 s).
    miku = @{
        Url = "https://go.moewalls.com/download.php?video=S2W2vu%2FU0DeKFp4UEOZI58g8P4%2Ffr03ObNf6IoAImImgYSmgVDz6uXezWXQ%3D"
        Referer = "https://moewalls.com/anime/miku-lakeside-stars-live-wallpaper/"
        Ext = "mp4"; Scale = "1920:1080"
        Fallback = @{ Url = "https://moewalls.com/wp-content/uploads/preview/2026/miku-lakeside-stars-preview.webm"; Ext = "webm"; Scale = "1280:720" }
    }
    reze = @{ Url = "https://media.wallpaperengine.space/wallpapers/v1/reze-under-cherry-blossoms-chainsaw-man.mp4"; Ext = "mp4"; Scale = "1920:1080" }
}

# reze-alt: a still taken at 8 s from the local SpoTUI recording of the Reze Arc poster wallpaper.
$altVideo = "$env:APPDATA\spicetify\Themes\SpoTUI-debug\assets\videos\reze-arc-poster.webm"
$altSeek = 8

if (-not (Test-Path $ThemesDir)) {
    throw "Vencord themes folder not found: $ThemesDir. Install Vencord first, or pass -ThemesDir."
}

Copy-Item "$repo\system24-reze.theme.css" "$ThemesDir\system24-reze.theme.css" -Force
Write-Host "Theme copied to $ThemesDir\system24-reze.theme.css"

if ($SkipWallpaper) { return }

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg is not on PATH. Install it (winget install Gyan.FFmpeg), open a new terminal, and run this again."
}

$names = if ($Wallpaper -eq "all") { @("miku", "reze", "reze-alt") } else { @($Wallpaper) }

foreach ($name in $names) {
    if ($name -eq "reze-alt") {
        # still from a local recording (not stored in this repo, nothing is downloaded)
        if (-not (Test-Path $altVideo)) {
            Write-Warning "reze-alt: the SpoTUI video was not found at $altVideo. No reze-alt-bg.jpg was made, so the theme will show no background image. Use -Wallpaper reze for a downloaded one."
            continue
        }
        $jpg = Join-Path $ThemesDir "reze-alt-bg.jpg"
        & ffmpeg -hide_banner -loglevel error -y -ss $altSeek -i $altVideo -frames:v 1 -vf "scale=1920:1080:flags=lanczos" -q:v 3 $jpg
        if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed to make $jpg" }
        Write-Host "Still saved: $jpg"
        continue
    }

    $src = $sources[$name]
    $tmp = Join-Path ([IO.Path]::GetTempPath()) "system24-reze-$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $clip = Join-Path $tmp "$name.$($src.Ext)"
        Write-Host "Downloading the $name clip..."
        $headers = @{}
        if ($src.Referer) { $headers.Referer = $src.Referer }
        try {
            Invoke-WebRequest $src.Url -OutFile $clip -UseBasicParsing -UserAgent "Mozilla/5.0" -Headers $headers
            if ((Get-Item $clip).Length -lt 1MB) { throw "download too small" }
        }
        catch {
            if (-not $src.Fallback) { throw }
            Write-Host "Full-quality download failed ($($_.Exception.Message)); using the smaller preview clip instead."
            $src = $src.Fallback
            $clip = Join-Path $tmp "$name.$($src.Ext)"
            Invoke-WebRequest $src.Url -OutFile $clip -UseBasicParsing -UserAgent "Mozilla/5.0"
        }

        $webp = Join-Path $ThemesDir "$name-bg-anim.webp"
        Write-Host "Converting to an animated WebP at $($src.Scale) (takes a few minutes)..."
        & ffmpeg -hide_banner -loglevel error -y -i $clip -vf "fps=24,scale=$($src.Scale):flags=lanczos" -an `
            -c:v libwebp_anim -lossless 0 -q:v 60 -compression_level 4 -loop 0 $webp
        if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed to make $webp" }
        Write-Host ("Wallpaper saved: {0} ({1:N1} MB)" -f $webp, ((Get-Item $webp).Length / 1MB))

        # still image (the theme uses it by default: the animated loop can make Discord's window flash black)
        $jpg = Join-Path $ThemesDir "$name-bg.jpg"
        & ffmpeg -hide_banner -loglevel error -y -i $clip -frames:v 1 -vf "scale=$($src.Scale):flags=lanczos" -q:v 3 $jpg
        if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed to make $jpg" }
        Write-Host "Still saved: $jpg"
    }
    finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "Done. In Discord: Vencord Settings > Themes > enable system24-reze, then press Ctrl+R."

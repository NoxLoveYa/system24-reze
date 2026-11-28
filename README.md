# system24-reze

My Discord theme: [system24](https://github.com/refact0r/system24) by refact0r, customised with:

- a dimmed Reze wallpaper behind everything (12% over black, like my SpoTUI `reze_cozy` theme), as a still image by default. The animated loop and the Miku wallpaper from `miku_cozy` are kept as commented-out options
- optional Windows Acrylic/Mica backdrop behind the window (off by default)
- see-through panels with a light blur, including the server list, user panel, input, search, call controls, message hover bar, emoji list, friends page and Active Now
- the same blurred wallpaper behind Settings and other modals
- status shown as a thin bar under the avatar instead of a corner chip
- ease-out curves on every theme transition
- a green accent (`#619643`) with no colour change when you hover a panel
- JetBrains Mono Nerd Font

It's made for **Vencord** on **Windows** (tested on Discord Canary).

## Setup on a new computer

You need:

- [Vencord](https://vencord.dev) installed in Discord
- [JetBrains Mono Nerd Font](https://www.nerdfonts.com/font-downloads) installed (otherwise Discord falls back to its own font)
- `ffmpeg` on your PATH, to build the wallpaper: `winget install Gyan.FFmpeg`, then open a new terminal

Then:

1. Clone the repo:

   ```powershell
   git clone https://github.com/NoxLoveYa/system24-reze.git
   cd system24-reze
   ```

2. Run the setup script. It copies the theme into Vencord's themes folder, downloads the wallpaper clip and makes a still JPG and an animated WebP from it, next to the theme (Reze by default; add `-Wallpaper all` to also build the Miku one):

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
   ```

3. In Discord, open **Settings → Vencord → Themes** and turn on **system24-reze**.

4. Turn off anything that would load system24 twice:
   - **Online Themes** tab: remove `https://refact0r.github.io/system24/build/system24.css` if it's there. The theme file already imports it.
   - **QuickCSS**: if it holds an older copy of these settings, empty it, or turn off **Enable Custom CSS**.

5. Press **Ctrl+R** to reload Discord.

### Script options

| Option | What it does |
|---|---|
| `-Wallpaper <name>` | `reze` (default), `miku`, or `all`. Builds `<name>-bg-anim.webp` in the themes folder |
| `-ThemesDir <path>` | Use another Vencord themes folder (default `%APPDATA%\Vencord\themes`, also used by Discord Canary/PTB) |
| `-SkipWallpaper` | Only copy the theme file, for example after pulling an update |

## Customising

Everything is in `system24-reze.theme.css`. Edit the copy in your themes folder for quick tests, or edit the repo copy and run the script with `-SkipWallpaper` to install it.

| What | Where |
|---|---|
| Accent colour | `--accent-1` … `--accent-5` |
| Wallpaper strength | `--wallpaper-opacity` (main window) and the `rgb(0 0 0 / 0.85)` layer in the modal rule (Settings and dialogs) |
| Acrylic / Mica backdrop | `--mica-tint`: solid `rgb(0 0 0)` hides it, `rgb(0 0 0 / 0.75)` shows it darkened. Needs the steps in **Acrylic / Mica** below |
| Blur strength | `--blur-amount` (`--panel-blur: off` removes it) |
| Call tiles (people without video) | `--tile-colour-opacity` (their profile colour, default `0.18`) and `--tile-blur` (default `16px`), set in a `body { }` block |
| Which wallpaper | `--background-image-url`: the still `reze-bg.jpg` is active; the animated `reze-bg-anim.webp` and `miku-bg-anim.webp` lines below it are commented out. Swap the comments to switch (run the script with `-Wallpaper miku` first for Miku) |
| Hover highlight on panels | `--border-hover`: raise the `0%` in the `color-mix` to bring the accent back |
| Font | `--font` and `--code-font` |
| Status bar thickness | the `height: 2px` in the status bar rule |

## Acrylic / Mica (optional)

The theme can show Windows' Acrylic or Mica backdrop behind the window. It's off by default (`--mica-tint: rgb(0 0 0)`).

1. In **Vencord Settings**, set **Background Material** to Acrylic or Mica, and turn on **Enable window transparency**. Without transparency, the window stays a flat grey and no CSS can change that.
2. Fully quit Discord from the tray icon and start it again.
3. Set `--mica-tint` to a see-through black, for example `rgb(0 0 0 / 0.75)`. Lower the alpha to see more of the backdrop.

With window transparency on, the window can't be resized by dragging its edges, and Windows' open/close animations for Discord stop. The backdrop only shows while the window is focused.

## Notes

- **The wallpapers aren't in this repo.** The script downloads the preview clips on each computer: Miku from moewalls.com, Reze (art by Vale茶花) from wallpaperengine.space. If a link stops working, put any animated WebP or image in the themes folder under the same name, or change `--background-image-url`.
- **Discord class names change.** Several fixes target Discord's own classes (for example `.searchBar_i16Ad0`). After a big Discord update, some of them may stop working and need new names.
- **Animated wallpaper flicker:** with the animated loop, Discord's window can flash black. That's why the still image is the default.
- **Performance:** the wallpaper is an animated WebP at 24 fps: Miku is 1920×1080 and 31 s (about 38 MB, built from the 4K original; the script falls back to the 720p preview if that download fails), Reze 1920×1080 (about 27 MB). Discord decodes it on the CPU and redraws the blurred panels every frame. If Discord feels slow, use the still image, set `--panel-blur: off`, or lower the `Scale` values in `scripts/setup.ps1`.

## Credits

- [system24](https://github.com/refact0r/system24) and [midnight](https://github.com/refact0r/midnight-discord) by refact0r
- Wallpapers: "Miku lakeside stars" (via moewalls.com), and "Reze under cherry blossoms" by Vale茶花

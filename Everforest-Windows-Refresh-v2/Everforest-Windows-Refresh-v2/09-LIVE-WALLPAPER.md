# Live wallpaper — use Lively as the primary player

The supplied video is already a suitable 1920×1080 H.264, 30 FPS source for Lively. It is about 4.67 seconds long and visually matches the cool storm / warm cloud / dark meadow design direction.

## Recommended Lively settings

1. Open Lively → Add wallpaper → choose `stormlight-over-fields.1920x1080.mp4`.
2. Apply it and select **Uniform to fill** / **Cover** so it fills the display without stretching the landscape.
3. Mute the video, keep speed at 1×, and leave the frame rate at its source rate initially.
4. Enable Start with Windows.
5. In Performance, set wallpaper playback to pause when another app is focused; also pause (or kill) it when a fullscreen app/game runs and pause it on battery if this is a laptop.
6. Disable wallpaper input if you want normal desktop clicks and widget interaction.
7. Use the included `wallpaper-still-2sec.png` as the static Windows wallpaper/lock-screen fallback so Mica and the desktop still frame match.

Lively's project documentation says it pauses video wallpaper when fullscreen applications/games run, and provides additional foreground-app and battery pause rules. The exact wording of settings can change between Lively versions.

## The supplied `lively-code.txt` is a different thing

That file is a 4,339-line C++ Windhawk mod, not a Lively preset. Its header identifies it as `Live Video Wallpaper - Fork`, targets `explorer.exe`, and declares GPL-3.0. It uses Windows Media Foundation and Direct3D 11 to draw a local video behind desktop icons, with `Ctrl+Alt+G` to choose a file, `Ctrl+Alt+H` to hide/pause, and an optional `Ctrl+Alt+D` profiler.

**Do not run this Windhawk wallpaper mod at the same time as Lively. Choose one player.** I recommend Lively first because it keeps video playback in a separate wallpaper application instead of adding another large custom mod to `explorer.exe`, which is already responsible for the taskbar and desktop shell.

The code's public project is available at https://github.com/sysakshay/wh-live-wallpaper. A static text scan of the supplied copy found local media / graphics / shell integration code and did not find common network-download or shell-launch calls. That is not a formal security audit or a guarantee that every line is safe; do not compile a third-party Explorer-injection mod just because a video tutorial demonstrates it.

## Optional compression

Only compress the video if playback stutters or you want a smaller archive. With FFmpeg installed, a 1080p 30 FPS copy can be produced with:

```powershell
ffmpeg -i "stormlight-over-fields.1920x1080.mp4" -an -c:v libx264 -preset medium -crf 22 -pix_fmt yuv420p -movflags +faststart "stormlight-1080p-light.mp4"
```

Keep the original video. Compare the new file's loop before replacing it. The clip is short, so a visible loop seam may matter more than a small file-size reduction.

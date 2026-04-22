# Steam deployment notes (Paint FPS)

This prototype can ship on Steam as a **distribution-only** build (no Steamworks API in the game) or you can add SDK features later.

## 1. Steamworks partner setup

1. Create a [Steamworks](https://partner.steamgames.com/) partner account and pay the per-title app fee when you register your app.
2. In the Steamworks dashboard, create a new app and fill in the minimum store page fields (even for a private beta).

## 2. Depots and launch options

1. Add **depots** for each OS you ship (for example `windows` and `linux`; macOS is optional and adds notarization/signing work).
2. Under **Installation** → **General Installation**, set the **Launch Executable** to your exported binary (for example `PaintFPS.exe` on Windows, `PaintFPS.x86_64` on Linux) and working directory to the game root (where the `.pck` lives if external, or the folder containing the fused binary).
3. For Godot **embedded PCK** exports, you often ship a single executable; otherwise ship the executable plus `*.pck` next to it per Godot’s export dialog.

## 3. Upload builds (SteamPipe / steamcmd)

Typical loop:

1. Install **steamcmd** on a build machine (Valve documents Windows and Linux flows).
2. Create a `app_build.vdf` (and depot VDFs) that reference your app ID, depot IDs, and local content root (the folder containing your exported game files).
3. Run `steamcmd` with `run_app_build` / `build_app` (exact script names depend on whether you use the legacy `steamcmd` buildupload or the newer `steamclient` tooling—follow the current Steamworks doc wizard).

4. Upload to a **beta branch** first, install from a Steam test account, and verify launch on target OS (including **Steam Deck** via the Linux build).

## 4. Optional: Steam API from Godot

If you want achievements, stats, or richer overlay integration:

- Use a maintained GDExtension such as **[GodotSteam](https://github.com/GodotSteam/GodotSteam)** and follow its Godot 4.x setup (editor plugin / prebuilt binaries / compile steps).
- Keep Steam API calls behind a thin wrapper so Linux/Windows export variants stay manageable.

## 5. Practical order for a first upload

1. Export **Windows** and **Linux** from Godot with matching version strings.
2. Zip each for backup, but Steam uploads an unzipped **content root**.
3. First upload to a **private** branch; when stable, promote to **default** or a public beta.

## 6. Steam Deck

Ship a **Linux x86_64** export. Test in Desktop Mode, then in Gaming Mode. Consider adding official controller glyphs later; mouse-and-keyboard is acceptable for a tiny prototype.

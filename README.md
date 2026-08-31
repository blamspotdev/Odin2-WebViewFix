# Odin2 WebView Allowlist — modern Google WebView on the AYN Odin2

The AYN Odin2's stock ROM freezes the system **WebView** at the built-in AOSP
build (**Chromium 101**). Google's own updatable WebView installs from the Play
Store but the ROM refuses to use it — its provider allowlist only lists the AOSP
package, so `dumpsys webviewupdate` reports Google's WebView as *"Invalid …
Incorrect signature."* Every app that renders web content (in-app browsers,
Electron-style apps, anything WebView-backed) is stuck on a 4-year-old engine —
modern sites break (CSS `dvh` units, newer JS, etc.).

These scripts **replace** the stock WebView in the framework's provider allowlist
with Google's — making `com.google.android.webview` (Chromium 150) the system's
**only** WebView provider — **without modifying the system partition**. The device
then uses the modern engine automatically, with nothing to select.

## How it works (and why it's safe)

- **Systemless.** Nothing in `/system` or `/product` is ever written — those are
  read-only (dm-verity) anyway. `apply.sh` installs a small **Magisk module**
  that mounts a tiny overlay APK over `/product/overlay` at boot. The overlay is
  a *static RRO* that **replaces** the framework's WebView allowlist with one that
  lists only Google's package (carrying Google's real signing certificate).
- **Checks first.** `apply.sh` only proceeds if Google's WebView
  (`com.google.android.webview`) is actually installed — replacing the allowlist
  while it is not installed would leave the device with **no valid WebView**.
- **Reversible.** `restore.sh` marks the module for removal. After a reboot the
  allowlist returns to stock (only `com.android.webview`), so the device falls
  back to the built-in WebView 101 automatically. The ROM files were never touched.
- **Odin2-only.** The decision is gated on `ro.product.model` = `Odin2`, so the
  scripts will not touch an unrelated device's WebView.
- **Auto-backup, once.** The first time you apply, `apply.sh` snapshots the
  pristine `framework-res.apk` to `/sdcard/webview-fwres-backup.apk`;
  re-running apply never overwrites it.

> **Trade-off of "replace":** because only Google's WebView is on the allowlist,
> there is no `com.android.webview` fallback. If Google's WebView is later removed
> or disabled, the device has no valid WebView and WebView-based apps will fail —
> run `restore.sh` (or reinstall Google's WebView) to recover.

## Important — how these scripts are written

The Odin2's **Settings → Odin settings → Run script as Root** runs a script
**one line at a time, each line in its own root shell**, and it **truncates very
long lines**. That means ordinary scripts (which rely on variables, `if`
blocks and here-docs carrying across lines) silently half-run — which is exactly
why an earlier revert appeared to "do nothing." So every line in these scripts
is deliberately self-contained: absolute paths, no variables, its own Odin2
check, short `printf` writes. They also run fine from a normal root shell
(`su -c 'sh apply.sh'`).

**Use the files exactly as they come out of the zip.** Don't open/re-save the
`.sh` files in a Windows editor — that can add hidden characters that break them.

## Requirements

- An **AYN Odin2** with **root** (Magisk).
- Keep **all files together** in `/sdcard/webview-allowlist/`
  (`WebViewAllowlist.apk` must sit beside the scripts).
- Install/update **Android System WebView** (Google's) from the Play Store first.
  `apply.sh` refuses to run if it is not installed (see the "replace" trade-off
  above), so this is required.

## Use

1. Copy `apply.sh`, `restore.sh` and `WebViewAllowlist.apk` into
   `/sdcard/webview-allowlist/` on the device.
2. **Apply:** Settings → Odin settings → **Run script as Root** → `apply.sh`
   (or `su -c 'sh /sdcard/webview-allowlist/apply.sh'`). Then **reboot**.
3. **Revert:** the same menu → `restore.sh` (or `su -c 'sh …/restore.sh'`).
   Then **reboot**.

## Troubleshooting

- **A reboot is required.** `restore.sh` switches the active WebView back
  immediately, but the overlay module is only removed on the next boot. Checking
  before you reboot will look unchanged.
- **Confirm it worked** at Settings → System → Developer options → **WebView
  implementation**: after **apply + reboot** it lists **only** *Android System
  WebView 150…*; after **restore + reboot** it lists **only** *Android System
  WebView 101…*. If the wrong one is still shown, you didn't reboot, or the script
  file was edited/mangled — re-copy it from the zip and run it again.

## Verified

Tested on an AYN Odin2 (Android 13, Magisk), **both** from adb (`sh apply.sh`)
**and** through Settings → Odin settings → Run script as Root: apply → reboot →
the allowlist lists ONLY `com.google.android.webview 150.0.7871.181` (picker shows
just it); restore → reboot → module + overlay gone, only `com.android.webview
101.0.4951.61` remains. The install-check was confirmed to abort cleanly when
Google's WebView is absent (no module built).

## Files

- `apply.sh` — install the overlay module (auto-backup + per-line Odin2 guard)
- `restore.sh` — revert to stock WebView and remove the module
- `WebViewAllowlist.apk` — the signed static-RRO overlay (must sit beside the scripts)

## Disclaimer

Root modification. It is designed to be safe and fully reversible, but you run it
at your own risk. Make sure you can boot to recovery / reflash before modifying a
device you can't afford to lose.

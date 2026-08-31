# Replace stock WebView engine on AYN Odin2

## What this is

The AYN Odin2 ships its system **WebView** locked to the built-in AOSP build (**Chromium 101**, from 2022). Google's own *Android System WebView* installs from the Play Store, but the ROM's provider allowlist refuses it — so JCode's browser/DevTools and any other WebView-backed app are stuck on an old engine, and many modern sites and web tools break.

This package makes **Google's WebView the system WebView** — **without modifying the system partition**. It installs a tiny, **systemless Magisk module** that overlays the framework's WebView allowlist so Google's WebView is accepted and used. It's fully reversible.

## Requirements

- An **AYN Odin2** (the scripts refuse to run on anything else)
- **Root** (Magisk)
- **Android System WebView** (Google's) installed/updated from the **Play Store** — `apply.sh` checks for it and won't run without it.

## Apply

1. **Extract** the zip. Copy **`apply.sh`**, **`restore.sh`**, and **`WebViewAllowlist.apk`** into **`/sdcard/webview-allowlist/`** on the Odin2 — all three in that one folder. *Use the files as-is; don't open/re-save the `.sh` files in a text editor.*
2. On the device: **Settings → Odin settings → Run script as Root → `apply.sh` → RUN**.
3. **Reboot.**
4. **Verify:** *Settings → System → Developer options → WebView implementation* should now list **only "Android System WebView 150…"** (or newer).

## Revert (undo)

1. **Settings → Odin settings → Run script as Root → `restore.sh` → RUN**.
2. **Reboot.** WebView returns to the stock built-in (101); the module removes itself and nothing is left behind.

## ⚠️ Warnings

- **Root modification — use at your own risk.** It is designed to be safe, systemless, and fully reversible (it never writes to `/system` or `/product`), but any root change carries risk. Make sure you can boot to recovery / reflash before applying.
- **Odin2 only.** Every step is gated on the device being an AYN Odin2.
- **This *replaces* the stock WebView** — Google's becomes the device's **only** WebView provider. **Keep Google's Android System WebView installed.** If you later uninstall or disable it, the device will have **no working WebView** (WebView apps will crash) until you run `restore.sh` or reinstall it.
- **A reboot is required** after both apply and restore.

*Tested on: AYN Odin2, Android 13 — Google WebView 150.0.7871.181.*

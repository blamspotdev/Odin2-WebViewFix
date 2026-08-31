#!/system/bin/sh
# Odin2 WebView Allowlist - APPLY (replace mode)
#
# Makes Google's modern WebView (Chromium 150) the Android framework's ONLY
# WebView provider, by overlaying the provider allowlist so it lists just
# com.google.android.webview (replacing the ROM's frozen com.android.webview,
# Chromium 101). Systemless: a Magisk module mounts a static-RRO overlay over
# /product/overlay at boot; /system and /product are never written. Revert =
# restore.sh.
#
# SAFETY: it only proceeds if Google's WebView (com.google.android.webview) is
# actually installed. Replacing the allowlist while it is NOT installed would
# leave the device with no valid WebView. NOTE the residual risk: if Google's
# WebView is later removed/disabled, there is no com.android.webview fallback —
# run restore.sh (or reinstall Google's WebView) to recover.
#
# RUNS TWO WAYS: `su -c 'sh apply.sh'` AND Odin settings > Run script as Root.
# That menu runs each line in its own separate root shell (no variables carry
# over, no if/for/here-docs) and truncates long lines. So a one-time "go" flag
# file carries the Odin2 + WebView-installed decision across the independent
# lines, and every line stays short and self-contained. Keep WebViewAllowlist.apk
# in /sdcard/webview-allowlist/. REBOOT after running.
rm -f /data/local/tmp/wv-allowlist-go
getprop ro.product.model | grep -q Odin2 && pm list packages com.google.android.webview | grep -q com.google.android.webview && touch /data/local/tmp/wv-allowlist-go
# Backup once (never overwritten on a re-run; framework-res.apk is never modified).
[ -f /data/local/tmp/wv-allowlist-go ] && [ ! -f /sdcard/webview-fwres-backup.apk ] && cp /system/framework/framework-res.apk /sdcard/webview-fwres-backup.apk
[ -f /data/local/tmp/wv-allowlist-go ] && rm -rf /data/adb/modules/webview_allowlist
[ -f /data/local/tmp/wv-allowlist-go ] && mkdir -p /data/adb/modules/webview_allowlist/system/product/overlay
[ -f /data/local/tmp/wv-allowlist-go ] && cp /sdcard/webview-allowlist/WebViewAllowlist.apk /data/adb/modules/webview_allowlist/system/product/overlay/WebViewAllowlist.apk
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'id=webview_allowlist\n' > /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'name=Odin2 WebView Allowlist\n' >> /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'version=1.0\n' >> /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'versionCode=1\n' >> /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'author=jcode\n' >> /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'description=Google WebView allowlist (replaces stock).\n' >> /data/adb/modules/webview_allowlist/module.prop
[ -f /data/local/tmp/wv-allowlist-go ] && printf '#!/system/bin/sh\n' > /data/adb/modules/webview_allowlist/service.sh
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'sleep 8\n' >> /data/adb/modules/webview_allowlist/service.sh
[ -f /data/local/tmp/wv-allowlist-go ] && printf 'cmd webviewupdate set-webview-implementation com.google.android.webview\n' >> /data/adb/modules/webview_allowlist/service.sh
[ -f /data/local/tmp/wv-allowlist-go ] && chmod -R 0755 /data/adb/modules/webview_allowlist
[ -f /data/local/tmp/wv-allowlist-go ] && chcon -R u:object_r:system_file:s0 /data/adb/modules/webview_allowlist/system
[ -f /data/local/tmp/wv-allowlist-go ] && echo "[webview-allowlist] installed - REBOOT to apply, revert with restore.sh"
getprop ro.product.model | grep -q Odin2 && [ ! -f /data/local/tmp/wv-allowlist-go ] && echo "[webview-allowlist] ABORTED: install Google WebView first, then re-run"
rm -f /data/local/tmp/wv-allowlist-go

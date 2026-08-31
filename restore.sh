#!/system/bin/sh
# Odin2 WebView Allowlist - RESTORE (revert to stock)
#
# Removes the systemless overlay module. On the next boot the framework's
# allowlist returns to stock (only com.android.webview), so the system falls
# back to the built-in WebView 101 automatically — no explicit provider switch
# is needed (and none is possible while the overlay is active, because
# com.android.webview is not on the overlaid allowlist until the module is gone).
# Nothing in /system or /product was ever changed.
#
# RUNS TWO WAYS: `su -c 'sh restore.sh'` AND Odin settings > Run script as Root.
# That menu runs each line in its own separate root shell, so each line here
# stands alone (absolute paths, its own Odin2 check). REBOOT after running.
#
# Two markers, on purpose: 'disable' stops Magisk mounting the module and running
# its service.sh on the next boot; 'remove' deletes it. Either one reverts you.
getprop ro.product.model | grep -q Odin2 && touch /data/adb/modules/webview_allowlist/disable
getprop ro.product.model | grep -q Odin2 && touch /data/adb/modules/webview_allowlist/remove
getprop ro.product.model | grep -q Odin2 && echo "[webview-allowlist] module marked for removal - REBOOT; stock com.android.webview (101) becomes the only provider again"

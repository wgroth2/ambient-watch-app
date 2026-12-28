---
trigger: always_on
description: Check for a wedged local Mac adb server and restart it first when Wear OS wireless debugging or adb pair/connect fails.
---

# ADB Wireless Debugging Troubleshooting Rule (ambient-watch-app)

Whenever `adb pair`, `adb connect`, or `adb mdns services` fails (especially with `error: protocol fault (couldn't read status message)` or an empty mDNS list while the watch is reachable on Wi-Fi):

1. **Test and restart the local `adb` server on the Mac first** before troubleshooting the watch:
   ```bash
   ~/Library/Android/sdk/platform-tools/adb kill-server && ~/Library/Android/sdk/platform-tools/adb start-server
   ```
2. **Check `adb mdns services` and `adb devices -l`** right after restarting—if the watch is already paired, connect directly to its `_adb-tls-connect._tcp` `IP:PORT` without re-pairing.

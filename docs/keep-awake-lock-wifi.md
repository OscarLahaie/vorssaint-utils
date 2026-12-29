# Locking and Wi-Fi loss during Keep Awake

In the Keep Awake menu, expand Options. The same switches appear in the energy settings. Lid locking, custom idle locking and Wi-Fi sleep are opt-in and apply only during a Keep Awake session.

* **Lock when the lid closes** requests the system lock on each closure. Enable closed-lid mode separately if the Mac should continue working with the lid shut. This uses the same private macOS lock function as Quick Toggles.
* **Lock after inactivity** defaults to **Follow macOS**. No custom timer runs. Display sleep is allowed by default, so players that keep the display on can prevent a display timeout. macOS controls the screen saver and password requirement. Switching back to this mode enables display sleep. You can override that separately.
* **Custom delay** can lock even during playback. It checks the time since keyboard, mouse or other input at the next possible lock deadline. It does not release the system wake assertion. Starting a session, waking or unlocking starts a fresh idle period. Display sleep remains an independent setting.
* **Sleep after Wi-Fi loss** starts a countdown when the Wi-Fi network path becomes unavailable. Starting offline does not count. A reconnection cancels the countdown. Ethernet does not cancel it. This monitors the Wi-Fi path, not the availability of a particular Internet service. At expiry, Keep Awake ends, restores ordinary sleep policy and requests system sleep even with the lid open. This suspends local work, even if you are using the Mac. Reconnecting while sleep policy is being restored cancels the Wi-Fi sleep request, but the session has already ended. A prompt for administrator authorization also cancels this request. Normal lid sleep still applies.

Both timers default to 5 minutes and accept 1–240 minutes. Turn off pause on lock to enable either lock option. Turn off mouse movement to enable idle locking.

If imported settings conflict, pause on lock takes precedence over both lock options and mouse movement takes precedence over idle locking. You can turn off either conflicting choice. If macOS cannot lock, the menu and settings show a warning. Use Control-Command-Q to lock manually.

## Manual verification

Use a development build with the official app and any independent lid-lock helper stopped. Avoid testing sleep during an important job.

1. Enable closed-lid mode and lid locking. Start a session and a local timestamp log. Close the lid, reopen and check that authentication is required and the log continued.
2. With the lid open, set idle locking to one minute. Move the pointer after 45 seconds. Verify the lock occurs a minute after that input and the session stays active after unlocking.
3. Start on Wi-Fi with a one-minute delay. Disconnect and reconnect after 30 seconds. Verify the Mac remains awake past the initial deadline. Disconnect again and leave it offline. Verify sleep and the end of the session. Repeat with closed-lid mode enabled.

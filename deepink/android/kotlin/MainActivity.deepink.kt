    // ---- Deep Ink: sleep screen over the lock screen --------------------------------
    // Called from Lua (plugins/deepink.koplugin) through JNI.

    @Suppress("DEPRECATION")
    fun deepInkShowWhenLocked(enable: Int) {
        runOnUiThread {
            val on = enable != 0
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                setShowWhenLocked(on)
            } else if (on) {
                window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
            }
        }
    }

    @Suppress("DEPRECATION")
    fun deepInkDismissKeyguard() {
        runOnUiThread {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val km = getSystemService(Context.KEYGUARD_SERVICE) as android.app.KeyguardManager
                km.requestDismissKeyguard(this, null)
            } else {
                // Older Android: step aside so the system lock screen (PIN,
                // pattern or swipe) comes to the front; Lua turns
                // show-when-locked back on once the device is unlocked.
                window.clearFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                window.addFlags(WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD)
            }
        }
    }

    // App-specific storage (Android/data/<package>/files): removed with the app,
    // so uninstalling Deep Ink leaves nothing behind.
    fun deepInkDataDir(): String {
        return getExternalFilesDir(null)?.absolutePath ?: filesDir.absolutePath
    }

    // Is there a PIN/pattern/password/fingerprint lock (not just a swipe)?
    fun deepInkIsSecure(): Int {
        val km = getSystemService(Context.KEYGUARD_SERVICE) as android.app.KeyguardManager
        return if (km.isKeyguardSecure) 1 else 0
    }

    fun deepInkIsLocked(): Int {
        val km = getSystemService(Context.KEYGUARD_SERVICE) as android.app.KeyguardManager
        return if (km.isKeyguardLocked) 1 else 0
    }

    @Suppress("DEPRECATION")
    fun deepInkIsScreenOn(): Int {
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        val on = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT_WATCH) pm.isInteractive else pm.isScreenOn
        return if (on) 1 else 0
    }
    // ---- end Deep Ink ----------------------------------------------------------------


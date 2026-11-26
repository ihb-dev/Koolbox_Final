package com.koolbox.driver

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Start the presence service so Android still delivers onTaskRemoved
        // to us when the user swipes the app away from Recents. The service
        // then writes `isOnline = false` directly via the native Firebase SDK
        // (the Flutter engine is already torn down at that point).
        try {
            startService(Intent(this, PresenceService::class.java))
        } catch (_: Exception) {
            // Non-fatal — driver will stay online until next app launch, but
            // everything else continues to work.
        }
    }
}

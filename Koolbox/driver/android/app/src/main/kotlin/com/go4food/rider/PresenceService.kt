package com.koolbox.driver

import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.util.Log
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore

/**
 * Lightweight background Service whose sole purpose is to catch
 * `onTaskRemoved` when the user swipes the app away from Recents.
 *
 * At that moment the Flutter engine is already torn down, so any Dart-side
 * lifecycle listener has missed its window. This service runs in the same
 * process but is kept alive by Android (via `android:stopWithTask="false"`
 * in the manifest) long enough to receive the task-removed callback and
 * issue a native Firestore write setting `isOnline = false` on the driver.
 *
 * Guard: if the driver has an active order (assigned / accepted / picked up),
 * we intentionally DO NOT go offline — otherwise we'd drop them mid-delivery.
 *
 * This file mirrors the proven pattern used in the MyTaxi driver app.
 */
class PresenceService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // No recurring work to restart; the service only matters while the
        // app task is alive to receive onTaskRemoved.
        return START_NOT_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        try {
            val uid = FirebaseAuth.getInstance().currentUser?.uid
            if (uid != null) {
                val db = FirebaseFirestore.getInstance()
                // Order statuses during which the driver is committed to an
                // in-progress delivery. Keep in sync with OrderStatus (Dart).
                val activeStatuses = listOf(
                    "driver_assigned",
                    "driver_accepted",
                    "driver_picked"
                )
                db.collection("orders")
                    .whereEqualTo("driverId", uid)
                    .whereIn("orderStatus", activeStatuses)
                    .limit(1)
                    .get()
                    .addOnSuccessListener { snap ->
                        if (snap.isEmpty) {
                            db.collection("driver").document(uid)
                                .update(
                                    mapOf(
                                        "isOnline" to false,
                                        "status" to "free"
                                    )
                                )
                                .addOnCompleteListener {
                                    Log.d("PresenceService", "isOnline=false write complete: ${it.isSuccessful}")
                                    stopSelf()
                                }
                        } else {
                            Log.d("PresenceService", "Active order in progress — leaving driver online")
                            stopSelf()
                        }
                    }
                    .addOnFailureListener {
                        Log.e("PresenceService", "Active order query failed", it)
                        stopSelf()
                    }
            } else {
                stopSelf()
            }
        } catch (e: Exception) {
            Log.e("PresenceService", "onTaskRemoved error", e)
            stopSelf()
        }
        super.onTaskRemoved(rootIntent)
    }
}

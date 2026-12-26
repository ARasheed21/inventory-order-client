package com.inventorymgmt.inventory_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Push messages name this channel, see contracts/push/notifications.md. Customers can turn it off in the
        // settings of their phone.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    "order_updates",
                    getString(R.string.order_updates),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
    }
}

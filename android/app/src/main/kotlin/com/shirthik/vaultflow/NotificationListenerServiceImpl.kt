package com.shirthik.vaultflow

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.app.Notification
import android.os.Bundle

class NotificationListenerServiceImpl : NotificationListenerService() {
    
    private val PAYMENT_PACKAGES = setOf(
        "com.google.android.apps.nbu.paisa.user", // Google Pay
        "com.phonepe.app", // PhonePe
        "net.one97.paytm", // Paytm
        "in.org.npci.upiapp", // BHIM UPI
        "com.whatsapp" // WhatsApp Pay notifications
    )

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        if (sbn == null) return

        val packageName = sbn.packageName ?: return
        
        // Skip ongoing/foreground notifications (music players, GPS, etc.)
        if (sbn.isOngoing) return
        
        // Filter: only capture payment apps or standard bank notifications
        val isPayment = PAYMENT_PACKAGES.contains(packageName)
        val isBank = packageName.contains("bank") || 
                     packageName.contains("card") || 
                     packageName.contains("pay") || 
                     packageName.contains("wallet") ||
                     packageName.contains("finance")
        
        if (isPayment || isBank) {
            val extras: Bundle = sbn.notification.extras ?: return
            val title = extras.getString(Notification.EXTRA_TITLE) ?: ""
            val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
            
            // Skip empty notifications
            if (title.isEmpty() && text.isEmpty()) return
            
            // Forward back to active Flutter UI thread
            MainActivity.sendNotification(title, text, packageName)
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        super.onNotificationRemoved(sbn)
        // Required override for Android 14+ compatibility — no action needed on removal
    }
}

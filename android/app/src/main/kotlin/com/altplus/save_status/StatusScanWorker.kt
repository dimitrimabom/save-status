package com.altplus.save_status

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.Locale
import java.util.concurrent.TimeUnit

/**
 * Looks at the status folders while the app is closed and tells the user about new statuses, at
 * most once an hour. Only runs when notifications are on in Settings. Nothing leaves the phone.
 */
class StatusScanWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        if (appVisible) return Result.success()
        // Written by the Flutter side (shared_preferences).
        val app = applicationContext.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        if (!app.getBoolean("flutter.notifications", false)) return Result.success()

        val lastVisit = app.getLong("flutter.lastVisit", 0)
        val dates = SOURCES.flatMap { source ->
            val tree = app.getString("flutter.tree.$source", null) ?: return@flatMap emptyList()
            try {
                StatusFolder.list(applicationContext.contentResolver, Uri.parse(tree))
                    ?.map { it["modified"] as Long } ?: emptyList()
            } catch (_: Exception) {
                emptyList()
            }
        }
        val unseen = dates.filter { it > lastVisit }
        val newest = unseen.maxOrNull() ?: return Result.success()

        val own = applicationContext.getSharedPreferences("status_scan", Context.MODE_PRIVATE)
        if (newest <= own.getLong(KEY_NOTIFIED_UP_TO, 0)) return Result.success()
        val now = System.currentTimeMillis()
        // Too soon after the last one: these statuses are counted again next time.
        if (now - own.getLong(KEY_NOTIFIED_AT, 0) < TimeUnit.HOURS.toMillis(1)) return Result.success()
        if (notify(unseen.size, isFrench(app))) {
            own.edit().putLong(KEY_NOTIFIED_UP_TO, newest).putLong(KEY_NOTIFIED_AT, now).apply()
        }
        return Result.success()
    }

    /** The language chosen in the app, else the phone's. */
    private fun isFrench(app: SharedPreferences) = when (app.getString("flutter.language", "system")) {
        "fr" -> true
        "en" -> false
        else -> Locale.getDefault().language == "fr"
    }

    private fun notify(count: Int, fr: Boolean): Boolean {
        val c = applicationContext
        val manager = NotificationManagerCompat.from(c)
        if (!manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL,
                if (fr) "Nouveaux statuts" else "New statuses",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            channel.description =
                if (fr) "Vous prévient quand une analyse trouve de nouveaux statuts."
                else "Tells you when a scan finds new statuses."
            c.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
        val text = when {
            count == 1 -> if (fr) "1 nouveau statut" else "1 new status"
            fr -> "$count nouveaux statuts"
            else -> "$count new statuses"
        }
        val open = PendingIntent.getActivity(
            c, 0, c.packageManager.getLaunchIntentForPackage(c.packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val notification = NotificationCompat.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(0xFF127A4A.toInt())
            .setContentTitle("Save Status")
            .setContentText(text)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        return try {
            manager.notify(NOTIFICATION_ID, notification)
            true
        } catch (_: SecurityException) {
            false
        }
    }

    companion object {
        /** The app is on screen: new statuses already show up there. */
        @Volatile
        var appVisible = false

        /** Names of the Dart `StatusSource` values. */
        private val SOURCES = listOf("whatsapp", "whatsappBusiness")
        private const val CHANNEL = "new_statuses"
        private const val NOTIFICATION_ID = 1
        private const val WORK = "status_scan"
        private const val KEY_NOTIFIED_UP_TO = "notifiedUpTo"
        private const val KEY_NOTIFIED_AT = "notifiedAt"

        fun schedule(context: Context, enabled: Boolean) {
            val work = WorkManager.getInstance(context)
            if (enabled) {
                work.enqueueUniquePeriodicWork(
                    WORK,
                    ExistingPeriodicWorkPolicy.KEEP,
                    PeriodicWorkRequestBuilder<StatusScanWorker>(30, TimeUnit.MINUTES).build()
                )
            } else {
                work.cancelUniqueWork(WORK)
            }
        }

        fun clearNotification(context: Context) =
            NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
    }
}

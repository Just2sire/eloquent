package com.just2sire.eloquent

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log

/**
 * Maintient le processus vivant pendant le téléchargement des modèles.
 *
 * Le téléchargement reste piloté par Dart : ce service ne fait qu'afficher une
 * notification de progression non supprimable, ce qui empêche Android de geler
 * l'application quand l'utilisateur la met en arrière-plan ou verrouille
 * l'écran. Il s'arrête dès que Dart signale la fin du téléchargement.
 */
class ModelDownloadService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action != ACTION_START && action != ACTION_PROGRESS) {
            stopSelf()
            return START_NOT_STICKY
        }

        val extras = intent ?: return stopQuietly()
        val title = extras.getStringExtra(EXTRA_TITLE) ?: return stopQuietly()
        val body = extras.getStringExtra(EXTRA_BODY) ?: ""
        val percent = extras.getIntExtra(EXTRA_PERCENT, 0)

        try {
            if (action == ACTION_START) {
                ensureChannel(
                    name = extras.getStringExtra(EXTRA_CHANNEL_NAME) ?: title,
                    description = extras.getStringExtra(EXTRA_CHANNEL_DESCRIPTION) ?: "",
                )
            }
            val notification = buildNotification(title, body, percent)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            running = true
        } catch (error: Exception) {
            // Service refusé (permission, restrictions d'arrière-plan) : le
            // téléchargement se poursuit dans l'application, sans notification.
            Log.w(TAG, "Service de premier plan refusé", error)
            running = false
            stopSelf()
        }

        return START_NOT_STICKY
    }

    override fun onDestroy() {
        running = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    private fun stopQuietly(): Int {
        stopSelf()
        return START_NOT_STICKY
    }

    private fun ensureChannel(name: String, description: String) {
        val channel = NotificationChannel(
            CHANNEL_ID,
            name,
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            this.description = description
            setShowBadge(false)
            setSound(null, null)
            enableVibration(false)
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(title: String, body: String, percent: Int): Notification {
        val builder = Notification.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(body)
            .setSmallIcon(R.drawable.notification_icon)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setProgress(PROGRESS_MAX, percent.coerceIn(0, PROGRESS_MAX), false)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }

        contentIntent()?.let(builder::setContentIntent)
        return builder.build()
    }

    /// Taper la notification ramène l'utilisateur dans l'application.
    private fun contentIntent(): PendingIntent? {
        val launch = packageManager.getLaunchIntentForPackage(packageName) ?: return null
        return PendingIntent.getActivity(
            this,
            0,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    companion object {
        private const val TAG = "ModelDownloadService"
        private const val CHANNEL_ID = "eloquent_downloads"
        private const val NOTIFICATION_ID = 20001
        private const val PROGRESS_MAX = 100

        private const val ACTION_START = "com.just2sire.eloquent.downloads.START"
        private const val ACTION_PROGRESS = "com.just2sire.eloquent.downloads.PROGRESS"

        private const val EXTRA_TITLE = "title"
        private const val EXTRA_BODY = "body"
        private const val EXTRA_PERCENT = "percent"
        private const val EXTRA_CHANNEL_NAME = "channelName"
        private const val EXTRA_CHANNEL_DESCRIPTION = "channelDescription"

        /// `true` entre `startForeground` et `onDestroy`.
        ///
        /// Une mise à jour tardive ne doit jamais recréer un service déjà fermé :
        /// c'est ce qui laissait une notification fantôme après un échec.
        @Volatile
        private var running = false

        fun start(
            context: Context,
            title: String,
            body: String,
            channelName: String,
            channelDescription: String,
        ) {
            val intent = Intent(context, ModelDownloadService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_BODY, body)
                putExtra(EXTRA_PERCENT, 0)
                putExtra(EXTRA_CHANNEL_NAME, channelName)
                putExtra(EXTRA_CHANNEL_DESCRIPTION, channelDescription)
            }
            context.startForegroundService(intent)
        }

        fun progress(context: Context, title: String, body: String, percent: Int) {
            if (!running) return

            val intent = Intent(context, ModelDownloadService::class.java).apply {
                action = ACTION_PROGRESS
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_BODY, body)
                putExtra(EXTRA_PERCENT, percent)
            }
            context.startForegroundService(intent)
        }

        fun stop(context: Context) {
            running = false
            context.stopService(Intent(context, ModelDownloadService::class.java))
        }
    }
}

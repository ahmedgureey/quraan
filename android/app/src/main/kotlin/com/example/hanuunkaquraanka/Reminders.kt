package com.example.hanuunkaquraanka

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import java.util.Calendar

/**
 * The daily reminder: one alarm at a time, set again each time it goes off.
 * The texts come from the app (lib/data/services/reminder_service.dart) and
 * are kept here because the app is not running when the alarm goes off.
 */
object Reminders {
    private const val CHANNEL = "daily_reminder"
    private const val NOTIFICATION = 1
    private const val MINUTES = "minutes"
    private const val TITLES = "titles"
    private const val BODIES = "bodies"
    private const val CHANNEL_NAME = "channelName"

    private fun store(context: Context) =
        context.getSharedPreferences("daily_reminder", Context.MODE_PRIVATE)

    private fun notifications(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun allowed(context: Context): Boolean = notifications(context).areNotificationsEnabled()

    fun save(
        context: Context,
        minutes: Int,
        titles: List<String>,
        bodies: List<String>,
        channelName: String,
    ) {
        store(context).edit()
            .putInt(MINUTES, minutes)
            .putString(TITLES, JSONArray(titles).toString())
            .putString(BODIES, JSONArray(bodies).toString())
            .putString(CHANNEL_NAME, channelName)
            .apply()
        createChannel(context, channelName)
        setNextAlarm(context)
    }

    fun cancel(context: Context) {
        store(context).edit().clear().apply()
        alarms(context).cancel(alarmIntent(context))
    }

    /** Does nothing when the reminder is off. */
    fun setNextAlarm(context: Context) {
        val minutes = store(context).getInt(MINUTES, -1)
        if (minutes < 0) return
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_MONTH, 1)
        }
        // Inexact: it may come some minutes later, and needs no permission.
        alarms(context).setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            next.timeInMillis,
            alarmIntent(context),
        )
    }

    fun show(context: Context) {
        val store = store(context)
        val titles = JSONArray(store.getString(TITLES, "[]"))
        val bodies = JSONArray(store.getString(BODIES, "[]"))
        val day = Calendar.getInstance().get(Calendar.DAY_OF_MONTH) - 1
        if (day >= titles.length() || day >= bodies.length() || !allowed(context)) return
        createChannel(context, store.getString(CHANNEL_NAME, null) ?: return)

        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val body = bodies.getString(day)
        val notification = builder(context)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(titles.getString(day))
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        notifications(context).notify(NOTIFICATION, notification)
    }

    private fun builder(context: Context): Notification.Builder =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

    private fun createChannel(context: Context, name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        notifications(context).createNotificationChannel(
            NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT),
        )
    }

    private fun alarms(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun alarmIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, ReminderReceiver::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
}

/**
 * Our own alarm has no action. The system's broadcasts (restart, app update,
 * new clock or time zone) only set the alarm again: the system drops or
 * misplaces it then.
 */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == null) Reminders.show(context)
        Reminders.setNextAlarm(context)
    }
}

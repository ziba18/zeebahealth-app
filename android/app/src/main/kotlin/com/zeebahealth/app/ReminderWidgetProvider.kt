package com.zeebahealth.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * The home-screen widget: her next medicine and appointment reminders.
 *
 * It reads what the app handed over through the flow_widget package (lib/utils/platform/home_widget.dart):
 * SharedPreferences "flutter_flow_widget", keys "flow_widget.data.<name>", each a JSON object {"t": type,
 * "v": value}. Only reminder times and a word for each ("Medicine", "Appointment", or her own label when she
 * switched names on) are there. Nothing from her record ever is.
 *
 * Light and dark: follows the phone unless the app is set to Light or Dark, then it follows the app.
 */
class ReminderWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = build(context)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    private data class Entry(val at: Long, val title: String)

    private fun read(context: Context, key: String): String? {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString("flow_widget.data.$key", null) ?: return null
        return try {
            val v = JSONObject(raw).opt("v")
            if (v == null || v == JSONObject.NULL) null else v.toString()
        } catch (_: Exception) {
            null
        }
    }

    private fun entries(context: Context, now: Long): List<Entry> {
        val raw = read(context, "entries") ?: return emptyList()
        return try {
            val list = JSONArray(raw)
            (0 until list.length()).mapNotNull { i ->
                val o = list.optJSONObject(i) ?: return@mapNotNull null
                val at = o.optLong("at", 0L)
                // Already happened: not "coming up" any more.
                if (at <= now) null else Entry(at, o.optString("title"))
            }.sortedBy { it.at }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun sameDay(a: Calendar, b: Calendar) =
        a.get(Calendar.YEAR) == b.get(Calendar.YEAR) && a.get(Calendar.DAY_OF_YEAR) == b.get(Calendar.DAY_OF_YEAR)

    private fun dayWord(context: Context, at: Long, now: Long): String {
        val day = Calendar.getInstance().apply { timeInMillis = at }
        val today = Calendar.getInstance().apply { timeInMillis = now }
        if (sameDay(day, today)) return read(context, "w_today") ?: "Today"
        today.add(Calendar.DAY_OF_YEAR, 1)
        if (sameDay(day, today)) return read(context, "w_tomorrow") ?: "Tomorrow"
        return SimpleDateFormat("EEE d MMM", Locale.UK).format(Date(at))
    }

    private fun build(context: Context): RemoteViews {
        val now = System.currentTimeMillis()
        val list = entries(context, now)
        val clock = SimpleDateFormat("HH:mm", Locale.UK)
        val views = RemoteViews(context.packageName, R.layout.widget_reminders)

        views.setTextViewText(
            R.id.widget_heading,
            read(context, "w_heading") ?: context.getString(R.string.widget_heading),
        )
        val first = list.firstOrNull()
        if (first == null) {
            views.setViewVisibility(R.id.widget_time, View.GONE)
            views.setViewVisibility(R.id.widget_title, View.GONE)
            views.setViewVisibility(R.id.widget_line2, View.GONE)
            views.setViewVisibility(R.id.widget_line3, View.GONE)
            views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
            views.setTextViewText(
                R.id.widget_empty,
                read(context, "w_empty") ?: context.getString(R.string.widget_empty),
            )
        } else {
            views.setViewVisibility(R.id.widget_empty, View.GONE)
            views.setViewVisibility(R.id.widget_time, View.VISIBLE)
            views.setViewVisibility(R.id.widget_title, View.VISIBLE)
            val day = dayWord(context, first.at, now)
            views.setTextViewText(R.id.widget_time, clock.format(Date(first.at)))
            views.setTextViewText(R.id.widget_title, "$day · ${first.title}")
            for ((i, id) in listOf(R.id.widget_line2, R.id.widget_line3).withIndex()) {
                val e = list.getOrNull(i + 1)
                views.setViewVisibility(id, if (e == null) View.GONE else View.VISIBLE)
                if (e != null) {
                    views.setTextViewText(
                        id,
                        "${dayWord(context, e.at, now)} ${clock.format(Date(e.at))} · ${e.title}",
                    )
                }
            }
        }

        // The app's own Light / Dark choice wins over the phone's; "system" leaves the layout's colours, which
        // have night variants.
        when (read(context, "theme")) {
            "light" -> paint(views, R.drawable.widget_bg_light, 0xFF1D1530.toInt(), 0xFF5B5270.toInt(), 0xFF6C3BD9.toInt())
            "dark" -> paint(views, R.drawable.widget_bg_dark, 0xFFF4F0FB.toInt(), 0xFFB9AFCF.toInt(), 0xFFB79CFF.toInt())
        }

        // A tap anywhere opens the app.
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let { launch ->
            launch.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            views.setOnClickPendingIntent(
                R.id.widget_root,
                PendingIntent.getActivity(
                    context, 0, launch,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }

        scheduleRedraw(context, first?.at)
        return views
    }

    private fun paint(views: RemoteViews, background: Int, ink: Int, ink2: Int, accent: Int) {
        views.setInt(R.id.widget_root, "setBackgroundResource", background)
        views.setTextColor(R.id.widget_time, ink)
        views.setTextColor(R.id.widget_title, accent)
        views.setTextColor(R.id.widget_heading, ink2)
        views.setTextColor(R.id.widget_empty, ink2)
        views.setTextColor(R.id.widget_line2, ink2)
        views.setTextColor(R.id.widget_line3, ink2)
    }

    /**
     * Redraw just after the next reminder's time, so it leaves the widget without waiting for the half-hourly
     * update. Inexact on purpose: no exact-alarm permission, and a minute late does not matter here.
     */
    private fun scheduleRedraw(context: Context, at: Long?) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val component = ComponentName(context, ReminderWidgetProvider::class.java)
        val ids = AppWidgetManager.getInstance(context).getAppWidgetIds(component)
        val intent = Intent(context, ReminderWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        }
        val pending = PendingIntent.getBroadcast(
            context, 1, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarms.cancel(pending)
        if (at != null && ids.isNotEmpty()) alarms.set(AlarmManager.RTC, at + 30_000L, pending)
    }

    override fun onDisabled(context: Context) {
        // The last widget was removed: nothing left to redraw.
        scheduleRedraw(context, null)
    }

    private companion object {
        // flow_widget's default SharedPreferences file (FlowWidgetStorage.DEFAULT_PREFS_NAME).
        const val PREFS = "flutter_flow_widget"
    }
}

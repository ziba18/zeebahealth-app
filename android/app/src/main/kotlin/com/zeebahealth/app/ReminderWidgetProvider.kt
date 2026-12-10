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
 * The home-screen widget: her next medicine and appointment reminders, and three buttons that open the app
 * straight on a new entry (Pain, Note, Bleeding; 10 Dec 2026). The buttons are the same for everyone and say
 * nothing about her: they only start an entry.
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
            views.setViewVisibility(R.id.widget_next, View.GONE)
            views.setViewVisibility(R.id.widget_line2, View.GONE)
            views.setViewVisibility(R.id.widget_line3, View.GONE)
            views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
            views.setTextViewText(
                R.id.widget_empty,
                read(context, "w_empty") ?: context.getString(R.string.widget_empty),
            )
        } else {
            views.setViewVisibility(R.id.widget_empty, View.GONE)
            views.setViewVisibility(R.id.widget_next, View.VISIBLE)
            views.setTextViewText(R.id.widget_time, clock.format(Date(first.at)))
            views.setTextViewText(R.id.widget_title, "${dayWord(context, first.at, now)} · ${first.title}")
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

        // The three ways in. Words come from the app (its language); the layout holds English until it has run.
        for ((i, b) in BUTTONS.withIndex()) {
            read(context, b.word)?.let { views.setTextViewText(b.label, it) }
            views.setOnClickPendingIntent(
                b.view,
                PendingIntent.getActivity(
                    context, 10 + i,
                    Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                        putExtra(EXTRA_ACTION, b.action)
                    },
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }

        // The app's own Light / Dark choice wins over the phone's; "system" leaves the layout's colours, which
        // have night variants.
        when (read(context, "theme")) {
            "light" -> paint(views, R.drawable.widget_bg_light, 0xFF2E1218.toInt(), 0xFF6A544D.toInt(), 0xFF7A1B38.toInt())
            "dark" -> paint(views, R.drawable.widget_bg_dark, 0xFFFBF0F3.toInt(), 0xFFCBB0B8.toInt(), 0xFFFF9DB6.toInt())
        }

        // A tap anywhere else opens the app.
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
        val dark = background == R.drawable.widget_bg_dark
        for (b in BUTTONS) {
            views.setInt(b.view, "setBackgroundResource", if (dark) R.drawable.widget_btn_dark else R.drawable.widget_btn_light)
            views.setTextColor(b.label, accent)
            views.setInt(b.icon, "setColorFilter", accent)
        }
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

    private data class QuickButton(val view: Int, val label: Int, val icon: Int, val action: String, val word: String)

    companion object {
        /** Intent extra on a button's tap: which entry to start. MainActivity hands it to the app. */
        const val EXTRA_ACTION = "com.zeebahealth.app.WIDGET_ACTION"

        // flow_widget's default SharedPreferences file (FlowWidgetStorage.DEFAULT_PREFS_NAME).
        private const val PREFS = "flutter_flow_widget"

        private val BUTTONS = listOf(
            QuickButton(R.id.widget_btn_pain, R.id.widget_btn_pain_label, R.id.widget_btn_pain_icon, "pain", "w_pain"),
            QuickButton(R.id.widget_btn_note, R.id.widget_btn_note_label, R.id.widget_btn_note_icon, "note", "w_note"),
            QuickButton(R.id.widget_btn_bleeding, R.id.widget_btn_bleeding_label, R.id.widget_btn_bleeding_icon, "bleeding", "w_bleeding"),
        )
    }
}

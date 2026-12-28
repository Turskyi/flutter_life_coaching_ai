package com.turskyi.lifecoach

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import java.util.Calendar

class LifeCoachQuestionWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        QuestionWidgetState.current(context)
        appWidgetIds.forEach { updateWidget(context, appWidgetManager, it) }
        scheduleMidnightUpdate(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_REFRESH -> {
                QuestionWidgetState.refresh(context)
                updateAll(context)
            }
            ACTION_MIDNIGHT_UPDATE,
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> updateAll(context)
        }
    }

    override fun onEnabled(context: Context) {
        scheduleMidnightUpdate(context)
    }

    companion object {
        private const val ACTION_REFRESH = "com.turskyi.lifecoach.widget.REFRESH_QUESTION"
        private const val ACTION_MIDNIGHT_UPDATE = "com.turskyi.lifecoach.widget.MIDNIGHT_UPDATE"
        private const val REQUEST_REFRESH = 501
        private const val REQUEST_MIDNIGHT = 502

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, LifeCoachQuestionWidget::class.java))
            QuestionWidgetState.current(context)
            ids.forEach { updateWidget(context, manager, it) }
            scheduleMidnightUpdate(context)
        }

        private fun updateWidget(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val selection = QuestionWidgetState.current(context)
            val question = QuestionCatalog.question(selection.questionId) ?: QuestionCatalog.all.first()
            val options = manager.getAppWidgetOptions(appWidgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 180)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
            val isLarge = minHeight >= 200
            val isSmall = minWidth < 180 && !isLarge
            val views = RemoteViews(context.packageName, R.layout.life_coach_question_widget)

            views.setTextViewText(
                R.id.widget_title,
                if (selection.language == "uk") "Питання коуча" else "Life Coach Question",
            )
            views.setTextViewText(R.id.widget_question, question.text(selection.language))
            views.setTextViewTextSize(
                R.id.widget_title,
                android.util.TypedValue.COMPLEX_UNIT_SP,
                if (isSmall) 9f else 12f,
            )
            views.setInt(R.id.widget_title, "setMaxLines", if (isSmall) 2 else 1)
            views.setTextViewTextSize(
                R.id.widget_question,
                android.util.TypedValue.COMPLEX_UNIT_SP,
                when {
                    isSmall -> 18f
                    isLarge -> 28f
                    else -> 22f
                },
            )
            views.setInt(R.id.widget_question, "setMaxLines", 12)
            views.setViewVisibility(
                R.id.widget_watermark,
                if (isSmall) View.GONE else View.VISIBLE,
            )
            views.setTextViewTextSize(
                R.id.widget_watermark,
                android.util.TypedValue.COMPLEX_UNIT_SP,
                if (isLarge) 250f else 165f,
            )
            val contextText = question.context(selection.language)
            views.setViewVisibility(
                R.id.widget_context,
                if (isLarge && contextText != null) View.VISIBLE else View.GONE,
            )
            if (isLarge && contextText != null) {
                views.setTextViewText(R.id.widget_context, contextText)
            }
            views.setViewVisibility(R.id.widget_hint, if (isSmall) View.GONE else View.VISIBLE)
            views.setTextViewText(
                R.id.widget_hint,
                if (selection.language == "uk") "Натисніть, щоб відповісти" else "Tap to answer",
            )
            views.setContentDescription(
                R.id.widget_question_container,
                question.text(selection.language),
            )
            views.setContentDescription(
                R.id.widget_refresh,
                if (selection.language == "uk") "Інше питання" else "Another question",
            )

            val chatUri = android.net.Uri.Builder()
                .scheme("lifecoaching")
                .authority("chat")
                .appendPath("question")
                .appendQueryParameter("questionId", question.id)
                .appendQueryParameter("instanceId", selection.instanceId)
                .build()
            val openIntent = Intent(Intent.ACTION_VIEW, chatUri, context, MainActivity::class.java)
            val openPendingIntent = PendingIntent.getActivity(
                context,
                appWidgetId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag(),
            )
            views.setOnClickPendingIntent(R.id.widget_question_container, openPendingIntent)

            val refreshIntent = Intent(context, LifeCoachQuestionWidget::class.java).apply {
                action = ACTION_REFRESH
            }
            val refreshPendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_REFRESH + appWidgetId,
                refreshIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag(),
            )
            views.setOnClickPendingIntent(R.id.widget_refresh, refreshPendingIntent)
            manager.updateAppWidget(appWidgetId, views)
        }

        private fun scheduleMidnightUpdate(context: Context) {
            val nextMidnight = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 1)
                set(Calendar.MILLISECOND, 0)
            }
            val intent = Intent(context, LifeCoachQuestionWidget::class.java).apply {
                action = ACTION_MIDNIGHT_UPDATE
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_MIDNIGHT,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag(),
            )
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC,
                nextMidnight.timeInMillis,
                pendingIntent,
            )
        }

        private fun immutableFlag(): Int =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
    }
}

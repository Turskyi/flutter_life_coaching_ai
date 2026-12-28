package com.turskyi.lifecoach

import android.content.Context
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.UUID

internal data class QuestionWidgetSelection(
    val questionId: String,
    val selectedDate: String,
    val instanceId: String,
    val recentQuestionIds: List<String>,
    val language: String,
)

internal object QuestionWidgetState {
    private const val FILE_NAME = "lifecoach_question_widget"
    private const val KEY_QUESTION_ID = "currentQuestionId"
    private const val KEY_SELECTED_DATE = "selectedDate"
    private const val KEY_INSTANCE_ID = "instanceId"
    private const val KEY_RECENT_IDS = "recentQuestionIds"
    private const val KEY_LANGUAGE = "language"

    fun setLanguage(context: Context, code: String): QuestionWidgetSelection {
        val prefs = context.getSharedPreferences(FILE_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString(KEY_LANGUAGE, normalizeLanguage(code)).apply()
        return current(context)
    }

    fun current(context: Context, nowMillis: Long = System.currentTimeMillis()): QuestionWidgetSelection {
        val prefs = context.getSharedPreferences(FILE_NAME, Context.MODE_PRIVATE)
        val language = prefs.getString(KEY_LANGUAGE, null)?.let(::normalizeLanguage)
            ?: if (Locale.getDefault().language == "uk") "uk" else "en"
        val today = localDateKey(nowMillis)
        val currentId = prefs.getString(KEY_QUESTION_ID, null)
        val instanceId = prefs.getString(KEY_INSTANCE_ID, null)
        if (currentId != null &&
            instanceId != null &&
            prefs.getString(KEY_SELECTED_DATE, null) == today &&
            QuestionCatalog.question(currentId) != null
        ) {
            return QuestionWidgetSelection(
                currentId,
                today,
                instanceId,
                validRecentIds(prefs.getStringSet(KEY_RECENT_IDS, emptySet()).orEmpty()),
                language,
            )
        }
        return selectNext(context, today, language)
    }

    fun refresh(context: Context, nowMillis: Long = System.currentTimeMillis()): QuestionWidgetSelection {
        val active = current(context, nowMillis)
        return selectNext(context, localDateKey(nowMillis), active.language)
    }

    private fun selectNext(
        context: Context,
        date: String,
        language: String,
    ): QuestionWidgetSelection {
        val prefs = context.getSharedPreferences(FILE_NAME, Context.MODE_PRIVATE)
        val currentId = prefs.getString(KEY_QUESTION_ID, null)
        val recent = validRecentIds(prefs.getStringSet(KEY_RECENT_IDS, emptySet()).orEmpty()).toMutableList()
        if (currentId != null &&
            QuestionCatalog.question(currentId) != null &&
            currentId !in recent
        ) {
            recent.add(currentId)
        }

        var available = QuestionCatalog.all.filter { it.id !in recent }
        if (available.isEmpty()) {
            recent.clear()
            if (currentId != null && QuestionCatalog.question(currentId) != null) {
                recent.add(currentId)
            }
            available = QuestionCatalog.all.filter { it.id !in recent }
        }
        if (available.isEmpty()) {
            recent.clear()
            available = QuestionCatalog.all
        }

        val next = available.random()
        recent.add(next.id)
        val instanceId = UUID.randomUUID().toString()
        prefs.edit()
            .putString(KEY_QUESTION_ID, next.id)
            .putString(KEY_SELECTED_DATE, date)
            .putString(KEY_INSTANCE_ID, instanceId)
            .putStringSet(KEY_RECENT_IDS, recent.toSet())
            .putString(KEY_LANGUAGE, normalizeLanguage(language))
            .apply()
        return QuestionWidgetSelection(next.id, date, instanceId, recent, normalizeLanguage(language))
    }

    private fun validRecentIds(ids: Set<String>): List<String> =
        ids.filter { QuestionCatalog.question(it) != null }

    private fun normalizeLanguage(code: String): String = if (code == "uk") "uk" else "en"

    private fun localDateKey(nowMillis: Long): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(Date(nowMillis))
}

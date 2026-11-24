package com.butcora.butcora

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * BUTCORA ana ekran widget'ı: sağlık skoru, bugünkü harcama ve "+ Ekle".
 * Değerler Dart tarafında (lib/core/logic/widget_data.dart) hazırlanır;
 * anahtarlar WidgetKeys ile aynı olmalı.
 */
class ButcoraWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    appWidgetIds.forEach { widgetId ->
      val views = RemoteViews(context.packageName, R.layout.butcora_widget).apply {
        setTextViewText(R.id.widget_score, widgetData.getString("score", null) ?: "–")
        setTextViewText(
            R.id.widget_score_label,
            widgetData.getString("score_label", null) ?: "Uygulamayı aç",
        )
        setTextViewText(R.id.widget_today, widgetData.getString("today", null) ?: "₺0")
        setTextViewText(
            R.id.widget_today_caption,
            widgetData.getString("today_caption", null) ?: "Bugün",
        )

        // Widget'a dokununca uygulama, "+ Ekle"ye dokununca işlem ekleme açılır.
        setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgetLaunchIntent.getActivity(
                context, MainActivity::class.java, Uri.parse("butcora://home")),
        )
        setOnClickPendingIntent(
            R.id.widget_add,
            HomeWidgetLaunchIntent.getActivity(
                context, MainActivity::class.java, Uri.parse("butcora://add")),
        )
      }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Android ana ekran widget'ı ile köprü.
class HomeWidgetService {
  HomeWidgetService._();

  static const _provider = 'com.butcora.butcora.ButcoraWidgetProvider';

  /// Widget'taki "+ Ekle" bu adresle uygulamayı açar.
  static const addUri = 'butcora://add';

  /// Değerleri kaydeder ve widget'ı yeniden çizdirir.
  static Future<void> update(Map<String, String> data) async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return;
    try {
      for (final entry in data.entries) {
        await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
    } catch (e) {
      // Widget eklenmemiş olabilir; uygulamayı etkilemesin.
      debugPrint('Widget güncellenemedi: $e');
    }
  }

  static bool isAddLink(Uri? uri) => uri?.host == 'add';

  /// Uygulama widget'tan açıldıysa o adres (soğuk başlangıç).
  static Future<Uri?> initialLink() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (_) {
      return null;
    }
  }

  /// Uygulama açıkken widget'a dokunulursa.
  static Stream<Uri?> get clicks => defaultTargetPlatform == TargetPlatform.android && !kIsWeb
      ? HomeWidget.widgetClicked
      : const Stream.empty();
}

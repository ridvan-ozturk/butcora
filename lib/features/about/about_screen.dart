import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/butcora_logo.dart';

/// Sürüm pubspec.yaml'dan (version: 1.0.0+1 -> "1.0.0").
final _versionFuture = PackageInfo.fromPlatform().then((i) => i.version).catchError((_) => '');

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _groups = [
    ('💭', 'Duyguyu görünür kıl', ['Duygu Analizi', 'Pişmanlık Testi', 'Emek Saati']),
    ('🧊', 'Dürtüyü yavaşlat', ['Soğuma Odası', 'Abonelik Radarı', 'Ya Olsaydı?']),
    ('🌳', 'İyi alışkanlığı ödüllendir', ['BUTCORA Ağacı', 'Finansal Sağlık Skoru', 'Kumbara']),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hakkında')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          const SizedBox(height: 8),
          const Center(child: ButcoraLogo(size: 96)),
          const SizedBox(height: 16),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Sadece ne harcadığını değil, neden harcadığını da gör.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: _versionFuture,
            builder: (context, snap) {
              final v = snap.data ?? '';
              return Text(
                v.isEmpty ? '' : 'Sürüm $v',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              );
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Duygusal Finans', style: textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Harcamalarımızı çoğu zaman mantık değil duygu yönetir. BUTCORA '
                    'yalnızca ne harcadığını kaydetmez; duygularını görünür kılar, '
                    'dürtülerini yavaşlatır ve iyi alışkanlıklarını ödüllendirir.',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final (emoji, title, items) in _groups) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: textTheme.titleSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(items.join(' · '), style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Text(
            'Geliştiren: Rıdvan Öztürk',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Mobil Uygulamalar Dersi Projesi · 2026',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Tüm veriler cihazında saklanır, internet bağlantısı gerekmez.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

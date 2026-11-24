import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/theme_mode_provider.dart';
import '../../data/providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Daha Fazla')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Hesaplar',
                  subtitle: 'Nakit, banka ve kart hesapların',
                  onTap: () => context.go('/more/accounts'),
                ),
                _MenuTile(
                  icon: Icons.category_rounded,
                  title: 'Kategoriler',
                  subtitle: 'İkon ve renkleriyle gelir/gider kategorileri',
                  onTap: () => context.go('/more/categories'),
                ),
                _MenuTile(
                  icon: Icons.savings_rounded,
                  title: 'Bütçeler',
                  subtitle: 'Kategori başına aylık limitler',
                  onTap: () => context.go('/more/budgets'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.radar_rounded,
                  title: 'Abonelik Radarı',
                  subtitle: 'Yenilemeler ve kullanılmayan abonelikler',
                  onTap: () => context.push('/subscriptions'),
                ),
                _MenuTile(
                  icon: Icons.savings_outlined,
                  title: 'Kumbara',
                  subtitle: 'Birikim hedeflerin',
                  onTap: () => context.push('/goals'),
                ),
                _MenuTile(
                  icon: Icons.settings_rounded,
                  title: 'Ayarlar',
                  subtitle: 'Saatlik ücret (Emek Saati) ve bildirimler',
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tema', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    // Büyük yazı boyutunda sığsın diye yalnızca metin.
                    segments: const [
                      ButtonSegment(value: ThemeMode.light, label: Text('Açık')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Koyu')),
                      ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) {
                      final settings = ref.read(settingsProvider);
                      ref.read(settingsProvider.notifier).update(
                            settings.copyWith(themeModeIndex: s.first.index),
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: scheme.primary.withValues(alpha: 0.12),
        child: Icon(icon, color: scheme.primary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

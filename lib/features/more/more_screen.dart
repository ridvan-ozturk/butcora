import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daha Fazla')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MenuCard(
            items: [
              _MenuItem(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Hesaplar',
                subtitle: 'Nakit, banka ve kart',
                onTap: () => context.go('/more/accounts'),
              ),
              _MenuItem(
                icon: Icons.category_rounded,
                title: 'Kategoriler',
                subtitle: 'İkon ve renkler',
                onTap: () => context.go('/more/categories'),
              ),
              _MenuItem(
                icon: Icons.savings_rounded,
                title: 'Bütçeler',
                subtitle: 'Aylık kategori limitleri',
                onTap: () => context.go('/more/budgets'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MenuCard(
            items: [
              _MenuItem(
                icon: Icons.radar_rounded,
                title: 'Abonelik Radarı',
                subtitle: 'Unutulan abonelikler',
                onTap: () => context.push('/subscriptions'),
              ),
              _MenuItem(
                icon: Icons.savings_outlined,
                title: 'Kumbara',
                subtitle: 'Birikim hedeflerin',
                onTap: () => context.push('/goals'),
              ),
              _MenuItem(
                icon: Icons.ac_unit_rounded,
                title: 'Soğuma Odası',
                subtitle: 'Almadan önce bekle',
                onTap: () => context.push('/cooling'),
              ),
              _MenuItem(
                icon: Icons.science_rounded,
                title: 'Ya Olsaydı?',
                subtitle: 'Tasarruf simülatörü',
                onTap: () => context.push('/what-if'),
              ),
              _MenuItem(
                icon: Icons.auto_graph_rounded,
                title: 'Gelecekteki Sen',
                subtitle: '1, 5 ve 10 yıllık projeksiyon',
                onTap: () => context.push('/future'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MenuCard(
            items: [
              _MenuItem(
                icon: Icons.settings_rounded,
                title: 'Ayarlar',
                subtitle: 'Tema, emek saati, CSV',
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final item in items)
            ListTile(
              onTap: item.onTap,
              leading: CircleAvatar(
                backgroundColor: scheme.primary.withValues(alpha: 0.12),
                child: Icon(item.icon, color: scheme.primary),
              ),
              title: Text(item.title),
              subtitle: Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
        ],
      ),
    );
  }
}

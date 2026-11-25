import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/csv_export.dart';
import '../../core/logic/labor_time.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/formatters.dart';
import '../../data/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final _wageController = TextEditingController(
    text: switch (ref.read(settingsProvider).hourlyWage) {
      final w? => amountToInput(w),
      null => '',
    },
  );
  final _salaryController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _wageController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _saveWage() async {
    final wage = parseAmount(_wageController.text);
    if (wage == null || wage <= 0) {
      _snack('Lütfen geçerli bir saatlik ücret girin.');
      return;
    }
    final settings = ref.read(settingsProvider);
    await ref.read(settingsProvider.notifier).update(settings.copyWith(hourlyWage: wage));
    if (mounted) FocusScope.of(context).unfocus();
    _snack('Saatlik ücret kaydedildi.');
  }

  /// Aylık net maaştan saatlik ücret: haftada 45 saat, ayda ~4,33 hafta.
  void _fromSalary() {
    final salary = parseAmount(_salaryController.text);
    if (salary == null || salary <= 0) return;
    final wage = salary / (45 * 4.33);
    _wageController.text = amountToInput(double.parse(wage.toStringAsFixed(2)));
    setState(() {});
  }

  Future<void> _exportCsv() async {
    final transactions = ref.read(transactionsProvider);
    if (transactions.isEmpty) {
      _snack('Dışa aktarılacak işlem yok.');
      return;
    }
    final csv = transactionsToCsv(
      transactions,
      categoryNames: {for (final c in ref.read(categoriesProvider)) c.id: c.name},
      accountNames: {for (final a in ref.read(accountsProvider)) a.id: a.name},
    );
    final now = DateTime.now();
    final name = 'butcora_islemler_${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}.csv';
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(csv), mimeType: 'text/csv', name: name)],
      fileNameOverrides: [name],
      subject: 'BUTCORA işlemleri',
      text: 'BUTCORA işlem dökümü (${transactions.length} işlem)',
    ));
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: AppColors.expense),
        title: const Text(
          'Tüm veriler silinsin mi?',
          style: TextStyle(color: AppColors.expense),
        ),
        content: const Text(
          'Tüm işlemlerin, bütçelerin, aboneliklerin ve hedeflerin kalıcı olarak '
          'silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hepsini sil'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    await ref.read(databaseProvider).clearAllData();
    if (!mounted) return;
    // Listeler boşalınca remindersProvider boş liste üretir ve
    // planlanmış tüm bildirimler iptal edilir.
    reloadAllData(ref);
    setState(() => _busy = false);
    _snack('Tüm veriler silindi. Temiz bir sayfayla başlıyorsun.');
  }

  Future<void> _resetToDemo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tüm veriler sıfırlansın mı?'),
        content: const Text(
          'Hesaplar, işlemler, bütçeler, abonelikler ve hedefler silinip demo '
          'verisi yeniden yüklenecek. Tema ve saatlik ücret korunur. '
          'Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    await ref.read(databaseProvider).resetToDemo();
    if (!mounted) return;
    reloadAllData(ref);
    setState(() => _busy = false);
    _snack('Veriler sıfırlandı, demo verisi yüklendi.');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final themeMode = ref.watch(themeModeProvider);
    final wage = parseAmount(_wageController.text);
    final example = laborTimeFor(1000, wage);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        // Sistem gezinme çubuğunun altında kalmasın.
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
        children: [
          _Section(
            title: 'Görünüm',
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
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
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              secondary: const Text('📳', style: TextStyle(fontSize: 24)),
              title: const Text('Salla-Gizle'),
              subtitle: const Text('Telefonu salla, tüm tutarlar ₺••• olsun. Tekrar salla, geri gelsin.'),
              value: ref.watch(settingsProvider).shakeToHide,
              onChanged: (v) {
                final s = ref.read(settingsProvider);
                ref.read(settingsProvider.notifier).update(s.copyWith(shakeToHide: v));
              },
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: '😬 Pişmanlık testi',
            subtitle: 'Bu tutarın üstündeki harcamalarını 3 gün sonra "memnun musun?" '
                'diye soralım (kira, fatura ve abonelikler hariç).',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in const [250.0, 500.0, 1000.0, 2000.0])
                  ChoiceChip(
                    label: Text(formatMoney(v).replaceAll(',00', '')),
                    selected: ref.watch(settingsProvider).effectiveRegretThreshold == v,
                    onSelected: (_) {
                      final s = ref.read(settingsProvider);
                      ref.read(settingsProvider.notifier).update(s.copyWith(regretThreshold: v));
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: '⏱ Emek Saati',
            subtitle: 'Saatlik kazancını gir; her harcamanın kaç saatlik '
                'çalışmana mal olduğunu gösterelim.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _wageController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Saatlik ücret',
                    prefixText: '${AppConstants.currencySymbol} ',
                    suffixText: '/ saat',
                  ),
                ),
                if (example != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Örnek: ${formatMoney(1000)} = ${formatLaborTime(example)} çalışma',
                    style: textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Bilmiyor musun? Aylık net maaştan hesapla '
                  '(haftada 45 saat çalışma varsayılır):',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _salaryController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Aylık net maaş',
                          prefixText: '${AppConstants.currencySymbol} ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: _fromSalary, child: const Text('Hesapla')),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _saveWage, child: const Text('Kaydet')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_active_rounded),
                  title: const Text('Test bildirimi gönder'),
                  subtitle: const Text('Abonelik hatırlatmaları böyle görünecek.'),
                  onTap: () async {
                    final granted = await NotificationService.instance.requestPermission();
                    if (!granted) {
                      _snack('Bildirim izni verilmedi. Telefon ayarlarından açabilirsin.');
                      return;
                    }
                    await NotificationService.instance.showTest();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: const Text('İşlemleri CSV olarak dışa aktar'),
                  subtitle: const Text('Excel veya Google E-Tablolar ile açılabilir.'),
                  onTap: _exportCsv,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded, color: AppColors.expense),
                  title: const Text(
                    'Örnek verileri yükle',
                    style: TextStyle(color: AppColors.expense),
                  ),
                  subtitle: const Text(
                    'Mevcut verilerin silinir, demo verisi bugüne göre yeniden kurulur.',
                  ),
                  trailing: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: _busy ? null : _resetToDemo,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: AppColors.expense),
                  title: const Text(
                    'Tüm verileri sil (boş başla)',
                    style: TextStyle(color: AppColors.expense),
                  ),
                  subtitle: const Text('Kategoriler ve tek bir "Nakit" hesabı kalır.'),
                  onTap: _busy ? null : _clearAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('Hakkında'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/about'),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '${AppConstants.appName} · tamamen çevrimdışı, verilerin yalnızca bu telefonda',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

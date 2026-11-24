import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/labor_time.dart';
import '../../core/services/notification_service.dart';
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

  @override
  void dispose() {
    _wageController.dispose();
    _salaryController.dispose();
    super.dispose();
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

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final wage = parseAmount(_wageController.text);
    final example = laborTimeFor(1000, wage);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('⏱ Emek Saati', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Saatlik kazancını gir; her harcamanın kaç saatlik '
                    'çalışmana mal olduğunu gösterelim.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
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
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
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
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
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
          ),
        ],
      ),
    );
  }
}

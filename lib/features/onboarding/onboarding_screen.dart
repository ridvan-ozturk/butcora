import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/labor_time.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/butcora_logo.dart';
import '../../data/providers.dart';

/// İlk açılış tanıtımı: 1) BUTCORA, 2) saatlik ücret, 3) bildirim izni.
/// Bitince demo verisi yüklenir ve Ana Sayfa açılır.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _wageController = TextEditingController();
  int _page = 0;
  bool _finishing = false;

  static const _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_page < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _finish(askPermission: false);
    }
  }

  Future<void> _finish({required bool askPermission}) async {
    if (_finishing) return;
    setState(() => _finishing = true);

    final notifications = NotificationService.instance;
    if (askPermission) await notifications.requestPermission();

    final db = ref.read(databaseProvider);
    final wage = parseAmount(_wageController.text);
    final settings = db.settings.get();
    await db.settings.save(settings.copyWith(
      hourlyWage: wage != null && wage > 0 ? wage : null,
      onboardingDone: true,
    ));
    await db.seedDemo();
    await notifications.scheduleSubscriptionReminders(
      db.subscriptions.getAll(),
      DateTime.now(),
    );

    if (!mounted) return;
    reloadAllData(ref);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLast = _page == _pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finishing ? null : () => _finish(askPermission: false),
                child: const Text('Atla'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  const _WelcomePage(),
                  _WagePage(controller: _wageController),
                  _NotificationPage(
                    busy: _finishing,
                    onAllow: () => _finish(askPermission: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  for (var i = 0; i < _pageCount; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  // Son sayfada asıl eylem "izin ver" düğmesi; bu ikincil kalsın.
                  if (isLast)
                    TextButton(
                      onPressed: _finishing ? null : _next,
                      child: const Text('Şimdilik değil'),
                    )
                  else
                    FilledButton(
                      onPressed: _finishing ? null : _next,
                      child: const Text('İleri'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageLayout extends StatelessWidget {
  const _PageLayout({required this.top, required this.title, required this.body, this.extra});

  final Widget top;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Center(child: top),
          const SizedBox(height: 32),
          Text(title, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(body, style: textTheme.bodyLarge),
          if (extra != null) ...[const SizedBox(height: 24), extra!],
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget feature(String emoji, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: textTheme.bodyMedium)),
            ],
          ),
        );

    return _PageLayout(
      top: const ButcoraLogo(size: 120),
      title: "BUTCORA'ya hoş geldin",
      body: 'Paranı internet olmadan, tamamen telefonunda takip et. '
          'Sadece ne harcadığını değil, neden harcadığını da gör.',
      extra: Column(
        children: [
          feature('🩺', 'Finansal Sağlık Skoru ve kişisel öneriler'),
          feature('📡', 'Abonelik Radarı: unuttuğun abonelikleri yakala'),
          feature('😊', 'Duygu Etiketi: hangi ruh halinde daha çok harcıyorsun?'),
          feature('🐷', 'Kumbara: hedefine günde ne kadar ayırmalısın?'),
        ],
      ),
    );
  }
}

class _WagePage extends StatefulWidget {
  const _WagePage({required this.controller});

  final TextEditingController controller;

  @override
  State<_WagePage> createState() => _WagePageState();
}

class _WagePageState extends State<_WagePage> {
  @override
  Widget build(BuildContext context) {
    final example = laborTimeFor(1000, parseAmount(widget.controller.text));
    return _PageLayout(
      top: const Text('⏱', style: TextStyle(fontSize: 88)),
      title: 'Emek Saati',
      body: 'Bir saatlik çalışman kaç ₺ ediyor? Her harcamanın kaç saatlik '
          'emeğine mal olduğunu göstereceğiz. İstersen boş bırak, sonra '
          'Ayarlar\'dan girebilirsin.',
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: widget.controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Saatlik ücret',
              prefixText: '${AppConstants.currencySymbol} ',
              suffixText: '/ saat',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            example == null
                ? 'Örnek: 250 ₺/saat ile 1.000 ₺ = 4 saat çalışma'
                : 'Örnek: ${formatMoney(1000)} = ${formatLaborTime(example)} çalışma',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _NotificationPage extends StatelessWidget {
  const _NotificationPage({required this.busy, required this.onAllow});

  final bool busy;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return _PageLayout(
      top: const Text('🔔', style: TextStyle(fontSize: 88)),
      title: 'Yenilemeden önce haber verelim',
      body: 'Aboneliklerin yenilenmeden bir gün önce bildirim göndeririz; '
          'kullanmadığın bir şey için para ödemezsin. Bildirimler yalnızca '
          'telefonunda oluşturulur, hiçbir veri dışarı gönderilmez.',
      extra: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: busy ? null : onAllow,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.notifications_active_rounded),
          label: const Text('Bildirimlere izin ver ve başla'),
        ),
      ),
    );
  }
}

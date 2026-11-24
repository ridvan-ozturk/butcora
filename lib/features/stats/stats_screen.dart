import 'package:flutter/material.dart';

import '../shell/placeholder_view.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İstatistik')),
      body: const PlaceholderView(
        icon: Icons.pie_chart_rounded,
        text: 'Kategori dağılımı ve aylık grafikler burada olacak.',
      ),
    );
  }
}

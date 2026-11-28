import 'package:flutter/material.dart';

import 'browser_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Uygulama içi tarayıcıyı açar (boykot kontrolü orada yapılır).
  void _openBrowser(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const BrowserScreen(initialUrl: 'https://www.google.com'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              _MainContent(onOpenBrowser: () => _openBrowser(context)),
              const _Footer(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Üst kısım: logo yer tutucusu + iki satırlı başlık
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.apps, size: 24, color: Colors.black54),
        ),
        const SizedBox(width: 12),
        const Text(
          'Uygulamamın\nLogo ve İsmi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

/// Orta kısım: banner + Google butonu
class _MainContent extends StatelessWidget {
  final VoidCallback onOpenBrowser;

  const _MainContent({required this.onOpenBrowser});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'resim banner',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 90,
          child: ElevatedButton(
            onPressed: onOpenBrowser,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade300,
              foregroundColor: Colors.black87,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              "Google'ı açacak",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

/// Alt kısım: ayarlar butonu + geri bildirim metni
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
          icon: const Icon(Icons.settings),
          label: const Text('ayarlar kısmı'),
        ),
        GestureDetector(
          onTap: () {
            // TODO: Geri bildirim işlemi
          },
          child: const Text(
            'eksik varsa\ngeri bildirme',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}

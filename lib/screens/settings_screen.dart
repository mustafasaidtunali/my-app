import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Menü öğeleri sırasıyla burada tanımlı.
  static const List<String> _menuItems = [
    'uygulama dili',
    'uygulama teması',
    'uygulama izinleri',
    'sürüm',
  ];

  void _onMenuTap(BuildContext context, String title) {
    // TODO: Her seçenek için ilgili sayfaya yönlendirme yapılabilir.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title seçildi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst kısım: başlık + altında geri oku
              const Text(
                'ayarlar',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Geri',
              ),

              // Menü butonları: kalan alana eşit aralıklarla yayılır
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in _menuItems)
                      _SettingsButton(
                        title: item,
                        onTap: () => _onMenuTap(context, item),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gri, yuvarlatılmış köşeli büyük menü butonu
class _SettingsButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SettingsButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade300,
          foregroundColor: Colors.black87,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

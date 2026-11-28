import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/boycott_site.dart';
import '../services/boycott_store.dart';
import 'boycott_list_screen.dart';

class BrowserScreen extends StatefulWidget {
  final String initialUrl;

  const BrowserScreen({
    super.key,
    this.initialUrl = 'https://www.google.com',
  });

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  final BoycottStore _store = BoycottStore.instance;

  // Kullanıcının "yoksay ve devam et" dediği alan adları.
  // Yalnızca bu ekran açık kaldığı sürece geçerlidir (geçici izin).
  final Set<String> _temporarilyAllowedHosts = {};

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final WebViewController _controller;

  // null değilse uyarı ekranı gösterilir.
  BoycottSite? _blockedSite;
  Uri? _blockedUri;

  int _progress = 0;
  bool _pageLoaded = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) => setState(() => _progress = progress),
          onPageStarted: _onPageStarted,
          onNavigationRequest: _handleNavigationRequest,
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onPageStarted(String url) {
    _pageLoaded = true;
    // Kullanıcı yazmıyorsa adres çubuğunu güncel adresle doldur.
    if (!_searchFocus.hasFocus) _searchController.text = url;
  }

  /// Adres boykot listesindeyse (ve geçici izin yoksa) kaydı döner.
  BoycottSite? _boycottMatchFor(Uri uri) {
    final host = BoycottStore.normalizeHost(uri.host);
    if (_temporarilyAllowedHosts.contains(host)) return null;
    return _store.match(uri);
  }

  /// Her gezinme isteğinde çalışır; listedeki site ise isteği durdurup uyarı gösterir.
  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);

    // Yalnızca ana sayfa gezinmesini kontrol ediyoruz (iframe/reklam istekleri hariç).
    if (request.isMainFrame && uri != null) {
      final site = _boycottMatchFor(uri);
      if (site != null) {
        setState(() {
          _blockedSite = site;
          _blockedUri = uri;
        });
        return NavigationDecision.prevent;
      }
    }
    return NavigationDecision.navigate;
  }

  /// Arama kutusu: link yazıldıysa o adrese gider, değilse Google'da arar.
  void _submitSearch(String input) {
    final text = input.trim();
    if (text.isEmpty) return;

    final uri = BoycottStore.parseUrl(text) ??
        Uri.https('www.google.com', '/search', {'q': text});

    setState(() {
      _blockedSite = null;
      _blockedUri = null;
    });
    _searchFocus.unfocus();
    _controller.loadRequest(uri);
  }

  /// "Bunu yoksay ve devam et": siteye geçici izin verir ve yüklemeye devam eder.
  void _ignoreAndContinue() {
    final uri = _blockedUri;
    if (uri == null) return;

    _temporarilyAllowedHosts.add(BoycottStore.normalizeHost(uri.host));
    setState(() {
      _blockedSite = null;
      _blockedUri = null;
    });
    _controller.loadRequest(uri);
  }

  /// "Vazgeç": uyarıyı kapatır. Henüz hiç sayfa açılmadıysa ekrandan çıkar.
  void _cancelBlocked() {
    setState(() {
      _blockedSite = null;
      _blockedUri = null;
    });
    if (!_pageLoaded) Navigator.pop(context);
  }

  /// Geri tuşu: önce uyarıyı kapatır, sonra sayfa geçmişinde geri gider,
  /// geçmiş yoksa ekrandan çıkar.
  Future<void> _handleBack() async {
    if (_blockedSite != null) {
      _cancelBlocked();
    } else if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: _handleBack,
        ),
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: _submitSearch,
          onTap: () => _searchController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: _searchController.text.length,
          ),
          decoration: InputDecoration(
            hintText: 'Ara veya adres yaz',
            isDense: true,
            filled: true,
            prefixIcon: const Icon(Icons.search),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.block),
            tooltip: 'Boykot listesi',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BoycottListScreen(),
              ),
            ),
          ),
        ],
        bottom: _progress < 100 && _blockedSite == null
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(value: _progress / 100),
              )
            : null,
      ),
      body: Stack(
        children: [
          // WebView her zaman altta durur; uyarı ekranı üstüne biner.
          WebViewWidget(controller: _controller),
          if (_blockedSite != null)
            _BlockedScreen(
              site: _blockedSite!,
              onIgnore: _ignoreAndContinue,
              onCancel: _cancelBlocked,
            ),
        ],
      ),
    );
  }
}

/// Uyarı ekranı: görsel + "boykot" metni + neden (istenirse) + butonlar
class _BlockedScreen extends StatefulWidget {
  final BoycottSite site;
  final VoidCallback onIgnore;
  final VoidCallback onCancel;

  const _BlockedScreen({
    required this.site,
    required this.onIgnore,
    required this.onCancel,
  });

  @override
  State<_BlockedScreen> createState() => _BlockedScreenState();
}

class _BlockedScreenState extends State<_BlockedScreen> {
  bool _showReason = false;

  @override
  Widget build(BuildContext context) {
    final reason = widget.site.reason.isEmpty
        ? 'Bu site için neden belirtilmemiş.'
        : widget.site.reason;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Uyarı görseli (yer tutucu). Kendi resminiz için:
                      // Image.asset('assets/blocked.png', height: 140)
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.gpp_maybe_outlined,
                          size: 72,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Girmeye çalıştığınız site boykot.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.site.host,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Neden yalnızca kullanıcı isterse görünür.
                      if (_showReason)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(reason, style: const TextStyle(fontSize: 15)),
                        )
                      else
                        TextButton(
                          onPressed: () => setState(() => _showReason = true),
                          child: const Text('Nedenini göster'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: widget.onIgnore,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Bunu yoksay ve devam et',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: widget.onCancel,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Vazgeç'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

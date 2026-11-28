import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/boycott_site.dart';

/// Boykot listesini tutar ve cihaza kaydeder (uygulama kapansa da silinmez).
class BoycottStore extends ChangeNotifier {
  BoycottStore._();

  static final BoycottStore instance = BoycottStore._();
  static const String _prefsKey = 'boycott_sites';

  final List<BoycottSite> _sites = [];

  List<BoycottSite> get sites => List.unmodifiable(_sites);

  /// Uygulama açılırken bir kez çağrılır.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _sites
        ..clear()
        ..addAll(
          list.map((e) => BoycottSite.fromJson(e as Map<String, dynamic>)),
        );
    } catch (_) {
      // Bozuk veri varsa liste boş başlar.
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_sites.map((s) => s.toJson()).toList()),
    );
  }

  /// "www." önekini ve büyük/küçük harf farkını yok sayar.
  static String normalizeHost(String host) =>
      host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');

  /// Kullanıcının yazdığı metni Uri'ye çevirir.
  /// Boşluk içeriyorsa veya alan adına benzemiyorsa null döner
  /// (arama kutusunda bu durumda Google araması yapılır).
  static Uri? parseUrl(String input) {
    var text = input.trim();
    if (text.isEmpty || text.contains(' ')) return null;
    if (!text.contains('://')) text = 'https://$text';

    final uri = Uri.tryParse(text);
    if (uri == null || !uri.host.contains('.')) return null;
    return uri;
  }

  bool containsHost(String host) {
    final normalized = normalizeHost(host);
    return _sites.any((s) => s.host == normalized);
  }

  /// Adres listedeki bir siteye (veya alt alan adına) aitse kaydı döner.
  BoycottSite? match(Uri uri) {
    final host = normalizeHost(uri.host);
    if (host.isEmpty) return null;

    for (final site in _sites) {
      if (host == site.host || host.endsWith('.${site.host}')) return site;
    }
    return null;
  }

  Future<void> add(Uri uri, String reason) async {
    final host = normalizeHost(uri.host);
    if (containsHost(host)) return;

    _sites.add(BoycottSite(host: host, reason: reason.trim()));
    notifyListeners();
    await _save();
  }

  Future<void> remove(BoycottSite site) async {
    _sites.remove(site);
    notifyListeners();
    await _save();
  }
}

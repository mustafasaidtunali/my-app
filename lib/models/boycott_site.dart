/// Boykot listesindeki tek bir site kaydı.
class BoycottSite {
  /// Normalize edilmiş alan adı (küçük harf, "www." olmadan).
  final String host;

  /// Link eklenirken yazılan neden (boş olabilir).
  final String reason;

  const BoycottSite({required this.host, required this.reason});

  factory BoycottSite.fromJson(Map<String, dynamic> json) => BoycottSite(
        host: json['host'] as String,
        reason: (json['reason'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {'host': host, 'reason': reason};
}

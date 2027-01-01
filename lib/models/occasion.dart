/// One occasion the pharmacy wants to mark: Ramadan, Eid, Mother's Day.
///
/// Everything here is optional except the name and the date window. An
/// occasion that is missing, switched off, or outside its window is simply
/// not shown; nothing else in the app changes.
class Occasion {
  const Occasion({
    required this.id,
    required this.nameAr,
    this.nameEn = '',
    this.messageAr = '',
    this.messageEn = '',
    this.imageUrl = '',
    this.tintHex = '',
    required this.startsOn,
    required this.endsOn,
    this.isActive = true,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String messageAr;
  final String messageEn;
  final String imageUrl;
  final String tintHex;
  final DateTime startsOn;
  final DateTime endsOn;
  final bool isActive;

  String name(bool isArabic) =>
      isArabic ? nameAr : (nameEn.isEmpty ? nameAr : nameEn);

  String message(bool isArabic) =>
      isArabic ? messageAr : (messageEn.isEmpty ? messageAr : messageEn);

  /// Live means switched on and today inside the window, inclusive.
  bool isLiveAt(DateTime now) {
    if (!isActive) return false;
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(startsOn.year, startsOn.month, startsOn.day);
    final to = DateTime(endsOn.year, endsOn.month, endsOn.day);
    return !today.isBefore(from) && !today.isAfter(to);
  }

  static DateTime? _date(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  /// Returns null instead of throwing: one bad row must not break the app.
  static Occasion? tryFromJson(Map<String, dynamic> json) {
    final nameAr = (json['name_ar'] ?? '').toString().trim();
    final from = _date(json['starts_on']);
    final to = _date(json['ends_on']);
    if (nameAr.isEmpty || from == null || to == null) return null;
    return Occasion(
      id: (json['id'] ?? '').toString(),
      nameAr: nameAr,
      nameEn: (json['name_en'] ?? '').toString(),
      messageAr: (json['message_ar'] ?? '').toString(),
      messageEn: (json['message_en'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      tintHex: (json['tint_hex'] ?? '').toString(),
      startsOn: from,
      endsOn: to,
      isActive: json['is_active'] == null ? true : json['is_active'] == true,
    );
  }
}

/// Kadrodaki kişinin türü.
enum PersonRole { player, coach, talent }

/// Sosyal medya bağlantısı (X, Twitch, Instagram...).
class SocialLink {
  const SocialLink({required this.platform, required this.url});

  final String platform;
  final String url;
}

/// Oyuncu, koç veya talent (yayıncı/içerik üreticisi).
class Person {
  const Person({
    required this.id,
    required this.nickname,
    required this.role,
    this.realName,
    this.position,
    this.country,
    this.bio,
    this.socials = const [],
  });

  final String id;
  final String nickname;
  final PersonRole role;
  final String? realName;

  /// Oyuncular için ajan rolü (Düellocu, Kontrolcü...); talent için görevi.
  final String? position;
  final String? country;
  final String? bio;
  final List<SocialLink> socials;
}

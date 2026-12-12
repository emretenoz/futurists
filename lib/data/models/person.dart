import 'game.dart';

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
    this.game,
    this.realName,
    this.position,
    this.country,
    this.bio,
    this.socials = const [],
  });

  final String id;
  final String nickname;
  final PersonRole role;

  /// Oyuncu ve koçlar bir kadroya aittir; talent'lar kulübün geneline (null).
  final Game? game;
  final String? realName;

  /// Oyuncunun oyundaki rolü (Düellocu, AWPer, Jungle...); talent için görevi.
  final String? position;
  final String? country;
  final String? bio;
  final List<SocialLink> socials;
}

class Hadith {
  final int id;
  final String arabic;
  final String translation;
  final String narrator;
  final String source;
  final String topic;

  const Hadith({
    required this.id,
    required this.arabic,
    required this.translation,
    required this.narrator,
    required this.source,
    required this.topic,
  });
}

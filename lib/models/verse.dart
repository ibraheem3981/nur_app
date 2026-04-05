class Verse {
  final int id;
  final String arabic;
  final String translation;
  final String surah;
  final int ayahNumber;
  final String topic;

  const Verse({
    required this.id,
    required this.arabic,
    required this.translation,
    required this.surah,
    required this.ayahNumber,
    required this.topic,
  });
}

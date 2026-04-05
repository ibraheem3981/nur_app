import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/verses_data.dart';
import '../widgets/content_card.dart';

class VerseScreen extends StatefulWidget {
  final List<String> favVerseIds;
  final Function(int) onFavToggle;

  const VerseScreen({
    super.key,
    required this.favVerseIds,
    required this.onFavToggle,
  });

  @override
  State<VerseScreen> createState() => _VerseScreenState();
}

class _VerseScreenState extends State<VerseScreen> {
  bool showFavOnly = false;

  @override
  Widget build(BuildContext context) {
    final displayed = showFavOnly
        ? allVerses.where((v) => widget.favVerseIds.contains(v.id.toString())).toList()
        : allVerses;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                Text(
                  'All Verses',
                  style: GoogleFonts.amiri(
                    fontSize: 26,
                    color: const Color(0xFFD4AF37),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => showFavOnly = !showFavOnly),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: showFavOnly ? const Color(0xFFD4AF37) : const Color(0xFF1B4332),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.bookmark,
                            size: 14,
                            color: showFavOnly ? Colors.black : const Color(0xFF8FB49A)),
                        const SizedBox(width: 4),
                        Text(
                          'Saved',
                          style: GoogleFonts.lato(
                            fontSize: 12,
                            color: showFavOnly ? Colors.black : const Color(0xFF8FB49A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final verse = displayed[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ContentCard(
                  arabic: verse.arabic,
                  translation: verse.translation,
                  subtitle: '${verse.surah} ${verse.ayahNumber}',
                  tag: verse.topic,
                  isFavorited: widget.favVerseIds.contains(verse.id.toString()),
                  onFavTap: () => widget.onFavToggle(verse.id),
                  accentColor: const Color(0xFF2D6A4F),
                ),
              );
            },
            childCount: displayed.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

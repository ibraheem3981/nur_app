import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/hadith_data.dart';
import '../widgets/content_card.dart';

class HadithScreen extends StatefulWidget {
  final List<String> favHadithIds;
  final Function(int) onFavToggle;

  const HadithScreen({
    super.key,
    required this.favHadithIds,
    required this.onFavToggle,
  });

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  bool showFavOnly = false;

  @override
  Widget build(BuildContext context) {
    final displayed = showFavOnly
        ? allHadiths.where((h) => widget.favHadithIds.contains(h.id.toString())).toList()
        : allHadiths;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                Text(
                  'All Hadith',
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
              final hadith = displayed[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ContentCard(
                  arabic: hadith.arabic,
                  translation: hadith.translation,
                  subtitle: hadith.source,
                  tag: hadith.topic,
                  isFavorited: widget.favHadithIds.contains(hadith.id.toString()),
                  onFavTap: () => widget.onFavToggle(hadith.id),
                  accentColor: const Color(0xFF1B4332),
                  showNarrator: true,
                  narrator: hadith.narrator,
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

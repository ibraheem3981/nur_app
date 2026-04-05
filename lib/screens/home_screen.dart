import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../data/verses_data.dart';
import '../data/hadith_data.dart';
import '../models/verse.dart';
import '../models/hadith.dart';
import '../widgets/content_card.dart';
import '../services/notification_service.dart';
import 'verse_screen.dart';
import 'hadith_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late Verse _dailyVerse;
  late Hadith _dailyHadith;
  bool _verseFavorited = false;
  bool _hadithFavorited = false;
  List<String> _favVerseIds = [];
  List<String> _favHadithIds = [];
  int _randomOffset = 0;

  @override
  void initState() {
    super.initState();
    _loadDailyContent();
    _loadFavorites();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
    _randomOffset = prefs.getInt('user_random_offset') ?? 0;

    if (isFirstLaunch) {
      await prefs.setBool('is_first_launch', false);
      
      // Random offset for this user so everyone gets something different
      final randomOffset = DateTime.now().millisecondsSinceEpoch % 1000;
      await prefs.setInt('user_random_offset', randomOffset);
      _randomOffset = randomOffset;

      if (mounted) {
        _showReminderSetup();
      }
    }

    if (mounted) {
      setState(() {
        _loadDailyContent();
      });
    }
  }

  void _showReminderSetup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF142B1E),
        title: Text(
          'Daily Reminders',
          style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
           'Would you like to setup a daily reminder to read the Verse and Hadith of the day?',
           style: GoogleFonts.lato(color: const Color(0xFF8FB49A)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Skip', style: GoogleFonts.lato(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2D6A4F),
            ),
            onPressed: () {
              Navigator.pop(context);
              _scheduleDailyReminder();
            },
            child: Text('Setup', style: GoogleFonts.lato(color: Colors.white)),
          ),
        ],
      )
    );
  }

  void _loadDailyContent() {
    // Pick content based on day of year + randomOffset so it changes daily and is randomized per user
    final dayOfYear = int.parse(DateFormat('D').format(DateTime.now()));
    final index = dayOfYear + _randomOffset;
    
    _dailyVerse = allVerses[index % allVerses.length];
    _dailyHadith = allHadiths[index % allHadiths.length];
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _favVerseIds = prefs.getStringList('fav_verses') ?? [];
      _favHadithIds = prefs.getStringList('fav_hadiths') ?? [];
      _verseFavorited = _favVerseIds.contains(_dailyVerse.id.toString());
      _hadithFavorited = _favHadithIds.contains(_dailyHadith.id.toString());
    });
  }

  Future<void> _toggleFav(String type, int id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = type == 'verse' ? 'fav_verses' : 'fav_hadiths';
    final currentList = prefs.getStringList(key) ?? [];
    final idStr = id.toString();

    if (currentList.contains(idStr)) {
      currentList.remove(idStr);
    } else {
      currentList.add(idStr);
    }

    await prefs.setStringList(key, currentList);
    
    setState(() {
      if (type == 'verse') {
        _favVerseIds = currentList;
        _verseFavorited = _favVerseIds.contains(_dailyVerse.id.toString());
      } else {
        _favHadithIds = currentList;
        _hadithFavorited = _favHadithIds.contains(_dailyHadith.id.toString());
      }
    });
  }

  Future<void> _scheduleDailyReminder() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF2D6A4F),
              onPrimary: Colors.white,
              surface: Color(0xFF142B1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      await NotificationService().requestPermissions();
      await NotificationService().scheduleDailyReminders(time);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Daily reminders scheduled for ${time.format(context)}'),
            backgroundColor: const Color(0xFF2D6A4F),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF0D1F17),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            // HOME TAB
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'نور',
                              style: GoogleFonts.amiri(
                                fontSize: 36,
                                color: const Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              today,
                              style: const TextStyle(
                                color: Color(0xFF8FB49A),
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _scheduleDailyReminder,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B4332),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: Color(0xFF8FB49A),
                            size: 22,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B4332),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFD4AF37),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Verse of the Day
                  Text(
                    'Verse of the Day',
                    style: GoogleFonts.lato(
                      color: const Color(0xFF8FB49A),
                      fontSize: 13,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ContentCard(
                    arabic: _dailyVerse.arabic,
                    translation: _dailyVerse.translation,
                    subtitle: '${_dailyVerse.surah} ${_dailyVerse.ayahNumber}',
                    tag: _dailyVerse.topic,
                    isFavorited: _verseFavorited,
                    onFavTap: () => _toggleFav('verse', _dailyVerse.id),
                    accentColor: const Color(0xFF2D6A4F),
                  ),
                  const SizedBox(height: 28),

                  // Hadith of the Day
                  Text(
                    'Hadith of the Day',
                    style: GoogleFonts.lato(
                      color: const Color(0xFF8FB49A),
                      fontSize: 13,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ContentCard(
                    arabic: _dailyHadith.arabic,
                    translation: _dailyHadith.translation,
                    subtitle: _dailyHadith.source,
                    tag: _dailyHadith.topic,
                    isFavorited: _hadithFavorited,
                    onFavTap: () => _toggleFav('hadith', _dailyHadith.id),
                    accentColor: const Color(0xFF1B4332),
                    showNarrator: true,
                    narrator: _dailyHadith.narrator,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),

            // VERSES TAB
            VerseScreen(
              favVerseIds: _favVerseIds,
              onFavToggle: (id) => _toggleFav('verse', id),
            ),

            // HADITH TAB
            HadithScreen(
              favHadithIds: _favHadithIds,
              onFavToggle: (id) => _toggleFav('hadith', id),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF111F17),
          border: Border(top: BorderSide(color: Color(0xFF2D6A4F), width: 0.5)),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          indicatorColor: const Color(0xFF2D6A4F),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Color(0xFFD4AF37)),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book, color: Color(0xFFD4AF37)),
              label: 'Verses',
            ),
            NavigationDestination(
              icon: Icon(Icons.format_quote_outlined),
              selectedIcon: Icon(Icons.format_quote, color: Color(0xFFD4AF37)),
              label: 'Hadith',
            ),
          ],
        ),
      ),
    );
  }
}

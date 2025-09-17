import 'settings.dart';
import 'bottom_navbar.dart';
import 'home_content.dart';
import 'dictionary.dart';
import '../utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:easy_localization/easy_localization.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  List<Widget> get _pages => [
    HomeContent(key: ValueKey(context.locale.toString())),
    DicoPage(key: ValueKey(context.locale.toString())),
    SettingsPage(key: ValueKey(context.locale.toString())),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _changeLanguage(String value) {
    Locale newLocale;
    switch (value) {
      case 'English':
        newLocale = const Locale('en');
        break;
      case 'Fon':
        newLocale = const Locale('fr', 'FON');
        break;
      default:
        newLocale = const Locale('fr');
    }

    context.setLocale(newLocale).then((_) {
      final translatedMessage = tr('language_selected', args: [value]);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            translatedMessage,
            style: GoogleFonts.notoSans(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.lightGreen.withValues(alpha: 0.6),
          elevation: 5,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.only(bottom: 30, left: 20, right: 20),
          duration: const Duration(seconds: 2),
          animation: CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOutBack,
          ),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.lightGreen,
        title: Text(
          tr('app_title'),
          style: GoogleFonts.notoSans(
            fontSize: screenWidth * 0.045,
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          Padding(
            padding: EdgeInsets.only(right: screenWidth * 0.03),
            child: PopupMenuButton<String>(
              icon: FaIcon(
                FontAwesomeIcons.language,
                color: AppColors.offWhite,
                size: screenWidth * 0.07,
              ),
              onSelected: _changeLanguage,
              itemBuilder: (BuildContext context) {
                final currentLocale = context.locale.toString();

                return <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'Français',
                    child: Text(
                      '🇫🇷 Français',
                      style: GoogleFonts.notoSans(
                        fontWeight: currentLocale == 'fr' ? FontWeight.bold : FontWeight.normal,
                        color: currentLocale == 'fr' ? AppColors.lightGreen : AppColors.earthBrown,
                      ),
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'English',
                    child: Text(
                      '🇺🇸 English',
                      style: GoogleFonts.notoSans(
                        fontWeight: currentLocale == 'en' ? FontWeight.bold : FontWeight.normal,
                        color: currentLocale == 'en' ? AppColors.lightGreen : AppColors.earthBrown,
                      ),
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'Fon',
                    child: Text(
                      '🇧🇯 Fongbē',
                      style: GoogleFonts.notoSans(
                        fontWeight: currentLocale == 'fr_FON' ? FontWeight.bold : FontWeight.normal,
                        color: currentLocale == 'fr_FON' ? AppColors.lightGreen : AppColors.earthBrown,
                      ),
                    ),
                  ),
                ];
              },
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
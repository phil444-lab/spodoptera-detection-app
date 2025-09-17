import '../utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      height: screenWidth * 0.2,
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.house, size: screenWidth * 0.065),
            label: tr('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.book, size: screenWidth * 0.065),
            label: tr('nav_encyclopedia'),
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.gear, size: screenWidth * 0.065),
            label: tr('nav_settings'),
          ),
        ],
        currentIndex: currentIndex,
        selectedItemColor: AppColors.forestGreen,
        unselectedItemColor: AppColors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: screenWidth * 0.035,
        unselectedFontSize: screenWidth * 0.032,
        selectedLabelStyle: GoogleFonts.notoSans(
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: GoogleFonts.notoSans(
          fontWeight: FontWeight.w400,
        ),
        showUnselectedLabels: true,
      ),
    );
  }
}

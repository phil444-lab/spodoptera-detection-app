import 'dart:io';
import '../utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vermi_scan/views/photo_display_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:easy_localization/easy_localization.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  // Function to take a photo
  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhotoDisplayPage(imageFile: File(photo.path)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('no_photo_taken'),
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
          duration: const Duration(seconds: 3),
          animation: CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOutBack,
          ),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
    }
  }

  // Function to import a photo from gallery
  Future<void> _importPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhotoDisplayPage(imageFile: File(photo.path)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('no_photo_selected'),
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
          duration: const Duration(seconds: 3),
          animation: CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOutBack,
          ),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Welcome message
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.05,
              vertical: screenHeight * 0.02,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tr('welcome_message'),
                      style: GoogleFonts.notoSans(
                        fontSize: screenWidth * 0.05,
                        color: AppColors.lightGreen,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      "assets/images/spodoptera_1.jpg",
                      height: screenWidth * 0.4,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.03),

                Text(
                  tr('intro_paragraph_1'),
                  style: GoogleFonts.notoSans(
                    fontSize: screenWidth * 0.04,
                    color: AppColors.earthBrown.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.justify,
                ),

                SizedBox(height: screenHeight * 0.015),

                Text(
                  tr('intro_paragraph_2'),
                  style: GoogleFonts.notoSans(
                    fontSize: screenWidth * 0.04,
                    color: AppColors.earthBrown.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.justify,
                ),

              ],
            ),
          ),

          // Option selection
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0.015,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Option 1: Take a photo
                Expanded(
                  child: GestureDetector(
                    onTap: _takePhoto,
                    child: Container(
                      height: screenHeight * 0.14,
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.lightGreen,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(
                            FontAwesomeIcons.camera,
                            color: AppColors.lightGreen,
                            size: screenWidth * 0.08,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            tr('option_camera_desc'),
                            style: GoogleFonts.notoSans(
                              fontSize: screenWidth * 0.04,
                              color: AppColors.lightGreen,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            softWrap: true,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(width: screenWidth * 0.04),

                // Option 2: Import an image
                Expanded(
                  child: GestureDetector(
                    onTap: _importPhoto,
                    child: Container(
                      height: screenHeight * 0.14,
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.lightGreen,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(
                            FontAwesomeIcons.image,
                            color: AppColors.lightGreen,
                            size: screenWidth * 0.08,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            tr('option_gallery_desc'),
                            style: GoogleFonts.notoSans(
                              fontSize: screenWidth * 0.035,
                              color: AppColors.lightGreen,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            softWrap: true,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
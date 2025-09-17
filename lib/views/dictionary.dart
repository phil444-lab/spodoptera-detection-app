import '../utilities/colors.dart';
import '../utilities/images_utils.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DicoPage extends StatefulWidget {
  const DicoPage({super.key});

  @override
  State<DicoPage> createState() => DicoState();
}

class DicoState extends State<DicoPage> {

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _sectionCard(
            context,
            title: tr("presentation_spodoptera_title"),
            images: [
              "assets/images/spodoptera_1.jpg",
              "assets/images/spodoptera_2.png",
              "assets/images/spodoptera_3.png",
              "assets/images/spodoptera_3_1.png",
              "assets/images/spodoptera_15.jpg",
            ],
            description: tr("presentation_spodoptera_desc"),
          ),
          _sectionCard(
            context,
            title: tr("life_cycle_title"),
            images: [
              "assets/images/spodoptera_4.png",
              "assets/images/spodoptera_5.png",
            ],
            description: tr("life_cycle_desc"),
          ),
          _sectionCard(
            context,
            title: tr("infestation_signs_title"),
            images: [
              "assets/images/spodoptera_6.png",
              "assets/images/spodoptera_7.png",
              "assets/images/spodoptera_10.jpg",
              "assets/images/spodoptera_11.jpg",
              "assets/images/spodoptera_12.jpg",
              "assets/images/spodoptera_13.jpg",
              "assets/images/spodoptera_14.jpg",
              "assets/images/spodoptera_16.jpg",
              "assets/images/spodoptera_17.jpg",
            ],
            description: tr("infestation_signs_desc"),
          ),
          _sectionCard(
            context,
            title: tr("control_methods_title"),
            images: [
              "assets/images/spodoptera_9.png",
            ],
            description: tr("control_methods_desc"),
          ),
          _sectionCard(
            context,
            title: tr("natural_enemies_title"),
            images: [
              "assets/images/spodoptera_8.png",
            ],
            description: tr("natural_enemies_desc"),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
      BuildContext context, {
        required String title,
        required List<String> images,
        required String description,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final imageCountText = '${images.length} ${images.length > 1 ? tr("text_img_dico_1") : tr("text_img_dico_2")}';

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.015,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.lightGreen, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: screenHeight * 0.25,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.all(8),
                    itemCount: images.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => showFullScreenImage(context, images[index]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            images[index],
                            width: MediaQuery.of(context).size.width * 0.87,
                            height: screenHeight * 0.25,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            if (images.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.04, top: screenHeight * 0.01),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      imageCountText,
                      style: GoogleFonts.notoSans(
                        fontSize: screenWidth * 0.03,
                        fontWeight: FontWeight.w600,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.notoSans(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    description,
                    style: GoogleFonts.notoSans(
                      fontSize: screenWidth * 0.038,
                      color: AppColors.earthBrown,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

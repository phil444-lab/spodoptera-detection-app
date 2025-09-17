import 'dart:io';

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/material.dart';
import '../utilities/colors.dart';

void showFullScreenImage(BuildContext context, String imagePath) {
  final screenWidth = MediaQuery.of(context).size.width;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withAlpha(150),
          elevation: 0,
          leading: IconButton(
            icon: FaIcon(
              FontAwesomeIcons.arrowLeft,
              color: AppColors.lightGreen,
              size: screenWidth * 0.08,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: InteractiveViewer(
            child: Image.asset(imagePath),
          ),
        ),
      ),
    ),
  );
}

void showFullScreenFileImage(BuildContext context, File imageFile) {
  final screenWidth = MediaQuery.of(context).size.width;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withAlpha(150),
          elevation: 0,
          leading: IconButton(
            icon: FaIcon(
              FontAwesomeIcons.arrowLeft,
              color: AppColors.lightGreen,
              size: screenWidth * 0.08,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: InteractiveViewer(
            child: Image.file(imageFile),
          ),
        ),
      ),
    ),
  );
}

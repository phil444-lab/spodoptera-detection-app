import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import '../utilities/images_utils.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utilities/loading.dart';
import '../utilities/colors.dart';
import 'dart:io';

class PhotoDisplayPage extends StatefulWidget {
  final File imageFile;
  const PhotoDisplayPage({super.key, required this.imageFile});

  @override
  State<PhotoDisplayPage> createState() => PhotoDisplayPageState();
}

class PhotoDisplayPageState extends State<PhotoDisplayPage> {
  late File imageFile;
  bool isAnalyzing = false;
  bool hasAnalyzed = false;
  bool isError = false;
  bool isWarning = false;
  String analysisResult = '';
  int? _lastTestId;
  int? _lastUserId;

  List<String> correctiveMeasuresKeys = [];

  @override
  void initState() {
    super.initState();
    imageFile = widget.imageFile;
  }

  Future<Position?> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<int?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  void _startAnalysis() async {
    setState(() {
      isAnalyzing = true;
      isError = false;
      isWarning = false;
    });

    final userId = await _getUserId();
    if (userId == null) {
      setState(() {
        isAnalyzing = false;
        hasAnalyzed = true;
        isError = true;
        analysisResult = tr('analysis_error_user_Id');
      });
      return;
    }

    final position = await _determinePosition();
    if (position == null) {
      setState(() {
        isAnalyzing = false;
        hasAnalyzed = true;
        isError = true;
        analysisResult = tr('analysis_error_user_position');
      });
      return;
    }

    // Vérifier si l'image est en JPEG
    final extension = path.extension(imageFile.path).toLowerCase();
    File fileToAnalyze = imageFile;

    if (extension != '.jpg' && extension != '.jpeg') {
      // Convertir en JPEG si ce n'est pas le cas
      final image = img.decodeImage(imageFile.readAsBytesSync());
      if (image == null) {
        setState(() {
          isAnalyzing = false;
          hasAnalyzed = true;
          isError = true;
          analysisResult =  tr('analysis_error_reading_image');
        });
        return;
      }

      // Sauvegarder l'image convertie en JPEG temporairement
      final tempDir = await getTemporaryDirectory();
      final tempPath = path.join(tempDir.path, 'converted_image.jpg');
      fileToAnalyze = File(tempPath)
        ..writeAsBytesSync(img.encodeJpg(image, quality: 85));
    }

    // Redimensionner l'image à 640x640
    final image = img.decodeImage(fileToAnalyze.readAsBytesSync());
    if (image == null) {
      setState(() {
        isAnalyzing = false;
        hasAnalyzed = true;
        isError = true;
        analysisResult =  tr('analysis_error_reading_image');
      });
      return;
    }

    final resizedImage = img.copyResize(image, width: 640, height: 640);

    // Sauvegarder l'image redimensionnée temporairement
    final tempDir = await getTemporaryDirectory();
    final tempPath = path.join(tempDir.path, 'resized_image.jpg');
    final resizedFile = File(tempPath)
      ..writeAsBytesSync(img.encodeJpg(resizedImage, quality: 85));

    // Envoyer l'image redimensionnée à l'API
    final apiService = ApiService();
    final apiFuture = apiService.uploadImage(
      imageFile: resizedFile,
      userId: userId,
      latitude: position.latitude,
      longitude: position.longitude,
    );

    // Naviguer vers la page de chargement en passant la future
    final response = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoadingPage(apiFuture: apiFuture),
      ),
    );

    print('Réponse de l\'API : $response');

    final List<dynamic>? correctiveMeasures = response['corrective_measures'];


    setState(() {
      correctiveMeasuresKeys = correctiveMeasures?.map((e) => e.toString()).toList() ?? [];
    });

    setState(() {
      isAnalyzing = false;
      hasAnalyzed = true;
      if (response['success'] == false) {
        isError = true;
        analysisResult = tr('analysis_failed');
      } else if (correctiveMeasures == null || correctiveMeasures.isEmpty) {
        analysisResult = tr('analysis_no_corrective_measures');
      } else {
        analysisResult = correctiveMeasures.join(', ');
      }
    });

    _lastTestId = response['test_id'];
    _lastUserId = userId;
  }

  void _askUserIfDetectionWorked(int userId, int observationId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(tr('detection_confirmation_title')),
          content: Text(tr('detection_confirmation_message')),
          actions: [
            TextButton(
              child: Text(tr('no')),
              onPressed: () async {
                Navigator.of(context).pop();
                await _sendDetectionFeedback(userId, observationId, false);
              },
            ),
            TextButton(
              child: Text(tr('yes')),
              onPressed: () async {
                Navigator.of(context).pop();
                await _sendDetectionFeedback(userId, observationId, true);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _sendDetectionFeedback(int userId, int observationId, bool success) async {
    final apiService = ApiService();
    final result = await apiService.updateTestSuccess(
      userId: userId,
      observationId: observationId,
      successAccordingUser: success,
    );
    print("Résultat envoi feedback: $result");
  }

  // Fonction pour prendre une photo
  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        imageFile = File(photo.path);
        hasAnalyzed = false;
        isError = false;
        isWarning = false;
        analysisResult = '';
      });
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
          backgroundColor: AppColors.lightGreen,
          elevation: 5,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
          duration: Duration(seconds: 3),
          animation: CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOutBack,
          ),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
    }
  }

  Future<void> _importPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo != null) {
      setState(() {
        imageFile = File(photo.path);
        hasAnalyzed = false;
        isError = false;
        isWarning = false;
        analysisResult = '';
      });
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
          backgroundColor: AppColors.lightGreen,
          elevation: 5,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
          duration: Duration(seconds: 3),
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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.lightGreen,
        leading: IconButton(
          icon: FaIcon(FontAwesomeIcons.arrowLeft, color: AppColors.white, size: screenWidth * 0.065,),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          tr('photo_analysis_title'),
          style: GoogleFonts.notoSans(
              fontSize: screenWidth * 0.045,
              color: AppColors.white,
              fontWeight: FontWeight.bold
          ),
        ),
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.02,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(screenWidth * 0.035),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.lightGreen.withValues(alpha: 0.4), AppColors.lightGreen.withValues(alpha: 0.2)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              tr('choose_other_image'),
                              style: GoogleFonts.notoSans(
                                fontSize: screenWidth * 0.045,
                                color: AppColors.earthBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.015),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Option 1 : Prendre une photo
                              Expanded(
                                child: GestureDetector(
                                  onTap: _takePhoto,
                                  child: Container(
                                    padding: EdgeInsets.all(screenWidth * 0.03),
                                    decoration: BoxDecoration(
                                      color: AppColors.offWhite,
                                      borderRadius: BorderRadius.circular(32),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.lightGreen.withValues(alpha: 0.25),
                                          offset: Offset(0, 4),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: FaIcon(
                                        FontAwesomeIcons.camera,
                                        color: AppColors.lightGreen,
                                        size: screenWidth * 0.07,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(width: screenWidth * 0.03),

                              // Option 2 : Importer une image
                              Expanded(
                                child: GestureDetector(
                                  onTap: _importPhoto,
                                  child: Container(
                                    padding: EdgeInsets.all(screenWidth * 0.03),
                                    decoration: BoxDecoration(
                                      color: AppColors.offWhite,
                                      borderRadius: BorderRadius.circular(32),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.lightGreen.withValues(alpha: 0.25),
                                          offset: Offset(0, 4),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: FaIcon(
                                        FontAwesomeIcons.image,
                                        color: AppColors.lightGreen,
                                        size: screenWidth * 0.07,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.01),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                    child: GestureDetector(
                      onTap: () {
                        showFullScreenFileImage(context, imageFile);
                      },
                      child: Container(
                        height: screenHeight * 0.4,
                        width: screenWidth * 0.9,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: FileImage(imageFile),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Alerte
                  if (hasAnalyzed)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(screenWidth * 0.03),
                        decoration: BoxDecoration(
                          color: isError
                              ? AppColors.lightGreen.withValues(alpha: 0.5)
                              : isWarning
                              ? AppColors.warning.withValues(alpha: 0.2)
                              : AppColors.danger.withValues(alpha: 0.2),

                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FaIcon(
                              isError
                                  ? FontAwesomeIcons.circleCheck
                                  : isWarning
                                  ? FontAwesomeIcons.triangleExclamation
                                  : FontAwesomeIcons.triangleExclamation,
                              color: isError
                                  ? AppColors.forestGreen
                                  : isWarning
                                  ? AppColors.warning
                                  : AppColors.danger,
                              size: screenWidth * 0.07,
                            ),

                            SizedBox(height: screenHeight * 0.02),

                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                              child: Text(
                                analysisResult,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.notoSans(
                                  fontSize: screenWidth * 0.04,
                                  color: isError
                                      ? AppColors.forestGreen
                                      : isWarning
                                      ? AppColors.warning
                                      : AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Recommandations
                  if (hasAnalyzed && correctiveMeasuresKeys.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('immediate_recommendations'),
                                style: GoogleFonts.notoSans(
                                  fontSize: screenWidth * 0.045,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.015),

                              BulletPoint(tr('rcdt_1')),
                              BulletPoint(tr('rcdt_2')),
                              BulletPoint(tr('rcdt_3')),
                              BulletPoint(tr('rcdt_4')),
                              BulletPoint(tr('rcdt_5')),
                              BulletPoint(tr('rcdt_6')),
                              BulletPoint(tr('rcdt_7')),
                              BulletPoint(tr('rcdt_8')),
                              BulletPoint(tr('rcdt_9')),
                              BulletPoint(tr('rcdt_10')),
                            ],
                          ),
                        ),
                      ),
                    ),

                  if (_lastTestId != null && _lastUserId != null)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                tr('confirm_detection_explanation'),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.notoSans(
                                  fontSize: screenWidth * 0.042,
                                  color: AppColors.earthBrown,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              ElevatedButton.icon(
                                onPressed: () {
                                  _askUserIfDetectionWorked(_lastUserId!, _lastTestId!);
                                },
                                label: Text(
                                  tr('confirm_detection_button'),
                                  style: GoogleFonts.notoSans(
                                    fontSize: screenWidth * 0.045,
                                    color: AppColors.offWhite,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.lightGreen,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.06,
                                    vertical: screenHeight * 0.015,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: screenHeight * 0.02,
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
            child: ElevatedButton(
              onPressed: () {
                if (!isAnalyzing) {
                  _startAnalysis();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightGreen,
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: Size(double.infinity, screenHeight * 0.06),
              ),
              child: isAnalyzing
                  ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: screenWidth * 0.05,
                        height: screenWidth * 0.05,
                        child: CircularProgressIndicator(
                          color: AppColors.offWhite,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Text(
                        tr('analyzing'),
                        style: GoogleFonts.notoSans(
                          fontSize: screenWidth * 0.05,
                          color: AppColors.offWhite,
                        ),
                      ),
                    ],
                  )
                  : Text(
                    hasAnalyzed ? tr('restart_analysis') : tr('start_analysis'),
                    style: GoogleFonts.notoSans(
                      fontSize: screenWidth * 0.05,
                      color: AppColors.offWhite,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget BulletPoint(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("• ", style: TextStyle(fontSize: 16)),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.notoSans(
              fontSize: 14,
              color: AppColors.earthBrown,
            ),
          ),
        ),
      ],
    ),
  );
}

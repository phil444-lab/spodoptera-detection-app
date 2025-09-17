import 'colors.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';

class LoadingPage extends StatefulWidget {
  final Future<Map<String, dynamic>> apiFuture;

  const LoadingPage({super.key, required this.apiFuture});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> with SingleTickerProviderStateMixin {
  double _progressValue = 0.0;
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    // Initialiser l'animation de la barre de progression
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Durée initiale estimée
    );

    // Animation pour aller de 0% à 90% avec une courbe fluide
    _progressAnimation = Tween<double>(begin: 0.0, end: 0.9).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut, // Courbe fluide pour un effet naturel
      ),
    )..addListener(() {
      setState(() {
        _progressValue = _progressAnimation.value;
      });
    });

    // Lancer l'animation initiale
    _controller.forward();

    // Attendre la réponse de l'API
    widget.apiFuture.then((response) {
      // Quand la réponse arrive, compléter l'animation jusqu'à 100%
      _controller.stop(); // Arrêter l'animation actuelle
      setState(() {
        _progressValue = 0.9; // S'assurer qu'on est à 90%
      });

      // Créer une nouvelle animation pour aller de 90% à 100%
      _controller.duration = const Duration(milliseconds: 500); // Transition rapide vers 100%
      _progressAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOut,
        ),
      )..addListener(() {
        setState(() {
          _progressValue = _progressAnimation.value;
        });
      });

      _controller.reset();
      _controller.forward().then((_) {
        // Une fois l'animation à 100%, retourner la réponse
        Future.delayed(const Duration(milliseconds: 200), () {
          Navigator.pop(context, response);
        });
      });
    }).catchError((error) {
      // En cas d'erreur, arrêter l'animation et retourner une erreur
      _controller.stop();
      setState(() {
        _progressValue = 1.0; // Compléter la barre pour cohérence visuelle
      });
      Future.delayed(const Duration(milliseconds: 200), () {
        Navigator.pop(context, {
          'success': false,
          'error': error.toString(),
        });
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: screenHeight * 0.04,
              width: screenWidth * 0.8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LiquidLinearProgressIndicator(
                  value: _progressValue,
                  valueColor: AlwaysStoppedAnimation(AppColors.lightGreen),
                  backgroundColor: Colors.white,
                  borderColor: Colors.transparent,
                  borderWidth: 0,
                  direction: Axis.horizontal,
                  center: Text(
                    "${(_progressValue * 100).toInt()}%",
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.04,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              tr('loading_text'),
              style: TextStyle(
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.bold,
                color: AppColors.lightGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
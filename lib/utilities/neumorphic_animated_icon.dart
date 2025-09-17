import 'package:flutter/material.dart';
import '../utilities/colors.dart';

class NeumorphicAnimatedIcon extends StatefulWidget {
  final VoidCallback onTap; // Callback pour ouvrir le drawer

  const NeumorphicAnimatedIcon({super.key, required this.onTap});

  @override
  State<NeumorphicAnimatedIcon> createState() => _NeumorphicAnimatedIconState();
}

class _NeumorphicAnimatedIconState extends State<NeumorphicAnimatedIcon> with TickerProviderStateMixin {
  double turns = 0.0;
  bool isClicked = false;
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return AnimatedRotation(
      turns: turns,
      curve: Curves.easeOutExpo,
      duration: const Duration(seconds: 1),
      child: GestureDetector(
        onTap: () {
          if (isClicked) {
            setState(() => turns -= 1 / 4);
            _controller.reverse();
          } else {
            setState(() => turns += 1 / 4);
            _controller.forward();
          }
          isClicked = !isClicked;
          widget.onTap(); // Appelle la fonction pour ouvrir le drawer
        },
        child: AnimatedContainer(
          duration: const Duration(seconds: 1),
          curve: Curves.easeInExpo,
          child: SizedBox(
            height: screenWidth * 0.1, // Taille adaptée pour l'AppBar
            width: screenWidth * 0.1, // Taille adaptée pour l'AppBar
            child: Center(
              child: AnimatedIcon(
                icon: AnimatedIcons.menu_close,
                progress: _controller,
                size: screenWidth * 0.08,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
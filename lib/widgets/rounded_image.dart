import 'package:flutter/material.dart';

class RoundedImage extends StatelessWidget {
  final String imagePath;
  final double size;
  final double borderRadius;
  final BoxDecoration? decoration;

  const RoundedImage({
    super.key,
    required this.imagePath,
    this.size = 100,
    this.borderRadius = 20,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: (decoration ?? BoxDecoration()).copyWith(
        borderRadius: BorderRadius.circular(borderRadius),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.contain, // Utilisez 'contain' pour les logos
        ),
      ),
    );
  }
}
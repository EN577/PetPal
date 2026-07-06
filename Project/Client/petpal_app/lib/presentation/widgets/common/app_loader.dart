import 'dart:math';
import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';

class AppLoader extends StatelessWidget {
  final bool isVisible;

  const AppLoader({super.key, required this.isVisible});

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox();
    return const _LoaderOverlay();
  }
}

class _LoaderOverlay extends StatefulWidget {
  const _LoaderOverlay();

  @override
  State<_LoaderOverlay> createState() => _LoaderOverlayState();
}

class _LoaderOverlayState extends State<_LoaderOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  static const List<String> _phrases = [
    'Cada mascota merece ser amada sin condiciones.',
    'Un animal en casa llena el corazón de alegría.',
    'Cuidar a un animal es cuidar de ti mismo.',
    'Los animales no tienen voz, pero sí tienen alma.',
    'El amor de una mascota no tiene precio.',
    'Adoptar es la forma más bonita de amar.',
    'Donde hay un animal, hay felicidad.',
    'Un hogar con mascotas nunca está vacío.',
    'Los animales nos enseñan a vivir el presente.',
    'Tu mascota te espera siempre con el mismo amor.',
  ];

  late final String _phrase;

  @override
  void initState() {
    super.initState();
    _phrase = _phrases[Random().nextInt(_phrases.length)];

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnim = Tween(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fadeAnim = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      color: AppColors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scaleAnim,
                child: Image.asset('assets/images/logo.png', height: 100),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _fadeAnim,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(decoration: TextDecoration.none),
                  child: Text(
                    _phrase,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: primaryColor,
                      height: 1.6,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

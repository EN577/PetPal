import 'package:flutter/material.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PetPalAppBar(title: 'Sobre Nosotros', showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Text('PetPal', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 32),
            _item(context, 'assets/images/sn_1.png',
                'Somos un equipo apasionado por los animales y su bienestar. '
                'Llevamos años conviviendo, aprendiendo y trabajando junto a ellos.'),
            const SizedBox(height: 32),
            _item(context, 'assets/images/sn_2.png',
                'Creemos en una relación responsable y consciente con el mundo animal. '
                'Promovemos el cuidado, la protección y la educación como pilares fundamentales.'),
            const SizedBox(height: 32),
            _item(context, 'assets/images/sn_3.png',
                'Nuestra app surge de la necesidad de conectar personas con información útil y confiable. '
                'Queremos fomentar una convivencia saludable.'),
            const SizedBox(height: 32),
            _item(context, 'assets/images/sn_4.png',
                'Trabajamos con compromiso, sensibilidad y responsabilidad. '
                'Escuchamos a la comunidad y aprendemos constantemente.'),
            const SizedBox(height: 40),
            Expanded(
              child: Text(
                'Soporte en: petpal@gmail.com',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, String image, String text) {
    return Row(
      children: [
        Image.asset(image, width: 120),
        const SizedBox(width: 20),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}

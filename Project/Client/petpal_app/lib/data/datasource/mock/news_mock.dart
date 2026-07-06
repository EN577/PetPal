import '../../models/news_model.dart';


class NewsMock {
  static List<News> getNews() {
    return [
      News(
        title: 'Los chimpancés alcohólicos',
        description:
            'Varios científicos han mostrado pruebas en un zoo de cómo los '
            'chimpancés pueden dar positivo en las pruebas de alcoholemia.',
        imageAsset: 'assets/images/chimp.png',
        content: 'Texto largo completo...',
      ),
      News(
        title: 'Bolivia libera un jaguar',
        description:
            'Tras un largo proceso de rehabilitación y protección del jaguar, '
            'hoy por fin se ha decidido que se vuelva a liberar en la Amazonia.',
        imageAsset: 'assets/images/jaguar.png',
        content:
            'Bolivia se alista para liberar por primera vez un jaguar rehabilitado '
            'en su territorio. La protagonista es Yaguara, una hembra que perdió '
            'a su madre en los incendios forestales de 2024. Tras ser perseguida '
            'y enjaulada en una estancia ganadera, fue rescatada por la Comunidad '
            'Inti Wara Yassi. Desde agosto de 2024 ha sido rehabilitada en el '
            'parque Ambue Ari, en la Amazonia boliviana. Allí aprendió habilidades '
            'esenciales como cazar, nadar y trepar en un recinto especialmente '
            'construido. En el día de hoy, después de todo lo logrado, por fin se '
            'ha logrado su liberación a la Amazonía boliviana.',
      ),
    ];
  }
}

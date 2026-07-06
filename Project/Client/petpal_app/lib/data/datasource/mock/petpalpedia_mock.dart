import 'package:petpal_app/data/models/article_model.dart';

class PetPalPediaMock {
  static List<Article> articles = [
    Article(
      id: '1',
      title: 'Alimentación saludable para tu perro',
      subtitle:
          'Descubre qué alimentos son beneficiosos para tu perro y cuáles debes evitar para mantenerle sano.',
      content:
          'Una dieta equilibrada es fundamental para la salud de tu perro. Los perros son omnívoros y necesitan una mezcla de proteínas, carbohidratos y grasas. Las proteínas de calidad como el pollo, el salmón o el cordero deben ser la base de su alimentación. Los carbohidratos como el arroz o la avena aportan energía sostenida. Evita alimentos como el chocolate, las uvas, las cebollas o el xilitol, que son tóxicos para los perros. Consulta siempre con tu veterinario para ajustar la dieta según la edad, raza y condición de salud de tu mascota.',
      image: '',
      animalType: 'Perro',
    ),
    Article(
      id: '2',
      title: 'Cómo cuidar a tu gato en verano',
      subtitle:
          'El calor puede ser peligroso para los felinos. Aprende a mantener a tu gato fresco y seguro durante los meses de calor.',
      content:
          'Los gatos regulan su temperatura de forma diferente a los humanos. En verano, asegúrate de que siempre tengan agua fresca disponible, preferiblemente en varios puntos de la casa. Proporciona zonas de sombra y ventiladas. Cepillar a tu gato con frecuencia ayuda a eliminar pelo muerto y mejora la circulación de aire. Si tu gato tiene acceso al exterior, evita que salga en las horas de mayor calor (entre las 12 y las 17h). Los síntomas de golpe de calor incluyen jadeo excesivo, babeo y letargo: en ese caso acude al veterinario de inmediato.',
      image: '',
      animalType: 'Gato',
    ),
    Article(
      id: '3',
      title: 'Las mejores razas de perros para familias',
      subtitle:
          'Si tienes hijos y buscas un compañero peludo, estas razas son perfectas por su carácter amigable y paciencia.',
      content:
          'El Golden Retriever es famoso por su carácter afable y su paciencia infinita con los niños. El Labrador Retriever es otro clásico familiar: activo, leal y muy inteligente. El Beagle es curioso y juguetón, ideal para familias activas. El Bichón Maltes es perfecto para espacios más pequeños y destaca por su ternura. El Boyero de Berna, aunque grande, es tremendamente gentil y cariñoso.',
      image: '',
      animalType: 'Perro',
    ),
    Article(
      id: '4',
      title: 'Primeros auxilios para mascotas',
      subtitle:
          'Aprende qué hacer ante una emergencia con tu mascota antes de llegar al veterinario.',
      content:
          'En caso de atragantamiento, intenta abrir la boca del animal con cuidado y retirar el objeto si es visible. Si sangra, aplica presión directa con un paño limpio. Ante una convulsión, protege al animal de golpes pero no lo sujetes. Si sospechas de envenenamiento, lleva al veterinario inmediatamente sin inducir el vómito salvo indicación médica.',
      image: '',
      animalType: 'General',
    ),
    Article(
      id: '5',
      title: 'Enriquecimiento ambiental para conejos',
      subtitle:
          'Los conejos necesitan estimulación mental y física. Descubre cómo crear un entorno enriquecedor para ellos.',
      content:
          'Los conejos son animales sociales e inteligentes que se aburren con facilidad. Proporciónales túneles, rampas y cajas donde esconderse. Los juguetes de madera no tratada les permiten roer y mantener los dientes sanos. El forraje variado —heno de diferentes tipos, hierbas aromáticas— estimula su olfato y los mantiene ocupados.',
      image: '',
      animalType: 'Conejo',
    ),
    Article(
      id: '6',
      title: 'Cuidados básicos de tu serpiente',
      subtitle:
          'Todo lo que necesitas saber para mantener a tu serpiente sana, activa y bien alimentada en cautividad.',
      content:
          'Las serpientes son reptiles que requieren condiciones muy específicas de temperatura y humedad. El terrario debe contar con una zona cálida de unos 30°C y otra más fresca de unos 24°C. La alimentación suele ser a base de ratones o ratas previamente congelados y descongelados. Consulta siempre con un veterinario especializado en reptiles.',
      image: '',
      animalType: 'Serpiente',
    ),
  ];
}

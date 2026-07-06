import 'package:petpal_app/data/models/order_item_model.dart';
import 'package:petpal_app/data/models/order_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/product_model.dart';


class PetMarktMock {
  static List<Product> products = [
    Product(
      id: '1',
      name: 'Pienso Premium Adulto',
      description: 'Pienso de alta calidad para perros adultos. Rico en proteínas de pollo y verduras.',
      price: 34.99, stock: 50, categoryId: '1', categoryName: 'Alimentación',
      averageRating: 4.5, reviewCount: 12,
    ),
    Product(
      id: '2',
      name: 'Rascador Torre para Gatos',
      description: 'Torre rascador de sisal natural con múltiples plataformas. Ideal para gatos activos.',
      price: 49.95, stock: 20, categoryId: '2', categoryName: 'Accesorios',
      averageRating: 4.2, reviewCount: 7, isWishlisted: true,
    ),
    Product(
      id: '3',
      name: 'Correa Extensible 5m',
      description: 'Correa extensible hasta 5 metros con sistema de freno. Para perros de hasta 25 kg.',
      price: 18.50, stock: 35, categoryId: '3', categoryName: 'Paseo',
      averageRating: 3.8, reviewCount: 5,
    ),
    Product(
      id: '4',
      name: 'Arena Aglomerante para Gatos',
      description: 'Arena de bentonita con fragancia de lavanda. Alta absorción. Bolsa de 10 kg.',
      price: 12.99, stock: 0, categoryId: '4', categoryName: 'Higiene',
      averageRating: 4.7, reviewCount: 22, isWishlisted: true,
    ),
    Product(
      id: '5',
      name: 'Comedero Automático',
      description: 'Comedero automático programable con 4 tomas diarias. Capacidad 2L.',
      price: 59.99, stock: 10, categoryId: '1', categoryName: 'Alimentación',
      averageRating: 4.0, reviewCount: 9,
    ),
    Product(
      id: '6',
      name: 'Champú Antipulgas Natural',
      description: 'Champú con aceite de árbol de té y lavanda. Suave para pieles sensibles. 400ml.',
      price: 8.95, stock: 80, categoryId: '4', categoryName: 'Higiene',
      averageRating: 4.3, reviewCount: 14,
    ),
    Product(
      id: '7',
      name: 'Juguete Interactivo Kong',
      description: 'Juguete rellenable de goma resistente. Ideal para estimular a tu perro.',
      price: 14.50, stock: 45, categoryId: '5', categoryName: 'Juguetes',
      averageRating: 4.8, reviewCount: 31,
    ),
    Product(
      id: '8',
      name: 'Transportín Plegable',
      description: 'Transportín de tela plegable con ventanas de malla. Homologado para cabina de avión.',
      price: 39.99, stock: 15, categoryId: '2', categoryName: 'Accesorios',
      averageRating: 4.1, reviewCount: 6,
    ),
    Product(
      id: '9',
      name: 'Terrario Starter Kit',
      description: 'Kit completo para serpientes o lagartos. Incluye sustrato, decoración y termómetro.',
      price: 89.99, stock: 8, categoryId: '2', categoryName: 'Accesorios',
      averageRating: 4.4, reviewCount: 3,
    ),
  ];

  static List<Order> orders = [
    Order(
      id: 'ORD-001',
      createdAt: DateTime(2025, 4, 12),
      totalPrice: 34.99 * 2,
      deliveryAddress: 'Calle Mayor 1', deliveryCountry: 'España',
      deliveryPostalCode: '28001', deliveryStatus: 'DELIVERED',
      paymentType: 'CREDIT_CARD',
      items: [
        OrderItem(productId: '1', productName: 'Pienso Premium Adulto',
            quantity: 2, unitPrice: 34.99, subtotal: 69.98),
      ],
    ),
    Order(
      id: 'ORD-002',
      createdAt: DateTime(2025, 5, 2),
      totalPrice: 18.50,
      deliveryAddress: 'Calle Mayor 1', deliveryCountry: 'España',
      deliveryPostalCode: '28001', deliveryStatus: 'SHIPPED',
      paymentType: 'PAYPAL',
      items: [
        OrderItem(productId: '3', productName: 'Correa Extensible 5m',
            quantity: 1, unitPrice: 18.50, subtotal: 18.50),
      ],
    ),
  ];

  static List<PetModel> userPets = [
    PetModel(id: 'pet1', name: 'Rocky', animalTypeName: 'Perro',
        dateOfBirth: DateTime(2020, 3, 15)),
    PetModel(id: 'pet2', name: 'Luna', animalTypeName: 'Gato',
        dateOfBirth: DateTime(2021, 7, 8)),
  ];
}

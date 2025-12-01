import '../models/dish_model.dart';
import '../models/promotion_model.dart';
import '../services/firestore_service.dart';

class HuancayoSeeder {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> seedData() async {
    // 1. Dishes
    final List<DishModel> dishes = [
      DishModel(
        id: '',
        name: 'Pachamanca a la Olla',
        description:
            'Tradicional plato andino con carnes de cerdo, res y pollo marinadas en hierbas (chincho y huacatay), cocidas lentamente con papas, habas y humitas.',
        price: 35.00,
        category: 'Plato Fuerte',
        ingredients: [
          'Cerdo',
          'Res',
          'Pollo',
          'Papas',
          'Habas',
          'Humitas',
          'Chincho',
          'Huacatay',
        ],
        origin:
            'Ancestral de los Andes Centrales, técnica milenaria de cocción.',
        imageUrl: 'https://placehold.co/600x400/orange/white?text=Pachamanca',
        isAvailable: true,
        isDailySpecial: true,
        nutritionalInfo: {'Calorías': 850, 'Proteínas': '45g'},
      ),
      DishModel(
        id: '',
        name: 'Papa a la Huancaína',
        description:
            'Entrada clásica de papas sancochadas cubiertas con una crema irresistible de ají amarillo, queso fresco y leche, decorada con huevo y aceituna.',
        price: 18.00,
        category: 'Entrada',
        ingredients: [
          'Papa Blanca',
          'Ají Amarillo',
          'Queso Fresco',
          'Leche Evaporada',
          'Huevo',
          'Aceituna',
        ],
        origin:
            'Huancayo, Junín. Creada durante la construcción del Ferrocarril Central.',
        imageUrl:
            'https://placehold.co/600x400/yellow/black?text=Papa+a+la+Huancaina',
        isAvailable: true,
        isDailySpecial: false,
        nutritionalInfo: {'Calorías': 450, 'Grasas': '20g'},
      ),
      DishModel(
        id: '',
        name: 'Trucha Frita',
        description:
            'Trucha fresca de los criaderos de Ingenio, frita hasta quedar crocante, acompañada de papas doradas, arroz y sarsa criolla.',
        price: 28.00,
        category: 'Plato Fuerte',
        ingredients: ['Trucha', 'Papas', 'Arroz', 'Cebolla', 'Limón'],
        origin: 'Valle del Mantaro, famosa por los criaderos de Ingenio.',
        imageUrl: 'https://placehold.co/600x400/blue/white?text=Trucha+Frita',
        isAvailable: true,
        isDailySpecial: true,
        nutritionalInfo: {'Calorías': 600, 'Omega-3': 'Alto'},
      ),
      DishModel(
        id: '',
        name: 'Cuy Chactado',
        description:
            'Cuy entero frito bajo piedra para lograr una piel ultra crocante y carne tierna, servido con papas picantes y salsa de maní.',
        price: 45.00,
        category: 'Plato Fuerte',
        ingredients: ['Cuy', 'Maíz', 'Papas', 'Ají Panca', 'Maní'],
        origin: 'Sierra Peruana, plato de celebración.',
        imageUrl: 'https://placehold.co/600x400/brown/white?text=Cuy+Chactado',
        isAvailable: true,
        isDailySpecial: false,
        nutritionalInfo: {'Calorías': 700, 'Proteínas': 'Alto'},
      ),
      DishModel(
        id: '',
        name: 'Patasca',
        description:
            'Sopa poderosa de mondongo y mote, cocida por horas para concentrar el sabor. Ideal para restaurar energías.',
        price: 22.00,
        category: 'Sopas',
        ingredients: [
          'Mondongo',
          'Mote',
          'Carne de Res',
          'Hierbabuena',
          'Cebolla China',
        ],
        origin: 'Andes Peruanos, conocida como "Sopa de Mote".',
        imageUrl: 'https://placehold.co/600x400/red/white?text=Patasca',
        isAvailable: true,
        isDailySpecial: false,
      ),
      DishModel(
        id: '',
        name: 'Chicharrón Colorado',
        description:
            'Carne de cerdo frita en su propia manteca con un aderezo especial de ají panca colorado, servido con papas y mote.',
        price: 30.00,
        category: 'Plato Fuerte',
        ingredients: ['Cerdo', 'Ají Panca', 'Papas', 'Mote'],
        origin: 'Huancayo, variante local del chicharrón.',
        imageUrl:
            'https://placehold.co/600x400/darkred/white?text=Chicharron+Colorado',
        isAvailable: true,
        isDailySpecial: true,
      ),
    ];

    // Insert Dishes
    for (final dish in dishes) {
      await _firestoreService.addDish(dish);
    }

    // 2. Promotions (Menu del Dia)
    final promotion = PromotionModel(
      id: '',
      title: 'Menú Huancaíno',
      description:
          'Disfruta de una experiencia completa: Entrada (Papa a la Huancaína) + Fondo (Pachamanca o Trucha) + Bebida.',
      discountPercent: 15.0,
      applicableDishes:
          [], // Would ideally link IDs, but for now we leave empty or fetch them
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      imageUrl: 'https://placehold.co/600x400/green/white?text=Menu+Huancaino',
      isActive: true,
    );

    await _firestoreService.addPromotion(promotion);
  }
}


 // Modelo que representa una tienda local.
class Shop {
  // Nombre de la tienda.
  final String name;

  // Categoría del negocio.
  final String category;

  // Distancia de la tienda.
  final String distance;

  // Emoji representativo.
  final String emoji;

  // Constructor de la tienda.
  const Shop({
    required this.name,
    required this.category,
    required this.distance,
    required this.emoji,
  });
}

// Modelo que representa un producto.
class Product {
  // Identificador del producto en Supabase.
  final int? id;

  // Nombre del producto.
  final String name;

  // Nombre de la tienda.
  final String shop;

  // Precio del producto.
  final String price;

  // Emoji predeterminado.
  final String emoji;

  // Descripción del producto.
  final String description;

  // Dirección de la imagen del producto.
  final String? imageUrl;

  // Constructor del producto.
  const Product({
    this.id,
    required this.name,
    required this.shop,
    required this.price,
    required this.emoji,
    required this.description,
    this.imageUrl,
  });
}

// Lista de tiendas de ejemplo.
const shops = [
  Shop(
    name: 'Frutas Doña Lupita',
    category: 'Frutas y verduras',
    distance: '0.8 km',
    emoji: '🥑',
  ),
  Shop(
    name: 'Panadería El Trigal',
    category: 'Pan y repostería',
    distance: '1.2 km',
    emoji: '🥖',
  ),
  Shop(
    name: 'Abarrotes La Esquina',
    category: 'Abarrotes',
    distance: '1.5 km',
    emoji: '🛒',
  ),
];

// Lista de productos de ejemplo.
const products = [
  Product(
    name: 'Manzana roja',
    shop: 'Frutas Doña Lupita',
    price: '\$32',
    emoji: '🍎',
    description: 'Manzanas frescas de temporada.',
  ),
  Product(
    name: 'Aguacate',
    shop: 'Frutas Doña Lupita',
    price: '\$45',
    emoji: '🥑',
    description: 'Aguacate fresco seleccionado.',
  ),
  Product(
    name: 'Bolillo',
    shop: 'Panadería El Trigal',
    price: '\$3',
    emoji: '🥖',
    description: 'Pan recién horneado.',
  ),
  Product(
    name: 'Leche',
    shop: 'Abarrotes La Esquina',
    price: '\$28',
    emoji: '🥛',
    description: 'Leche para consumo diario.',
  ),
];

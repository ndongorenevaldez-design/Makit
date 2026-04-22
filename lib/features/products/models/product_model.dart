class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String ownerId; // renamed from farmerId to ownerId for clarity

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.ownerId,
  });

  /// Factory constructor creates a Product from a Firestore document map
  factory Product.fromMap(String documentId, Map<String, dynamic> map) {
    if (map.isEmpty) {
      throw Exception("Empty product data");
    }

    return Product(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      ownerId: map['ownerId'] ?? '',
    );
  }

  /// Converts Product instance to Map for Firestore storage
  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'ownerId': ownerId,
      };
}

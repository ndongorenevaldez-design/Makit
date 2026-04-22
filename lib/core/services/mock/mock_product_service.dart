import '../../repositories/product_repository.dart';

class MockProductService implements ProductRepository {
  final List<Map<String, dynamic>> _mockProducts = [
    {
      'id': 'p1',
      'ownerId': 'mock-user-123',
      'name': 'Fresh Tomatoes',
      'description': 'Organically grown fresh tomatoes from the farm.',
      'price': 15.5,
      'stock': 100,
      'images': ['https://via.placeholder.com/150'],
    },
    {
      'id': 'p2',
      'ownerId': 'farmer-456',
      'name': 'Cassava Roots',
      'description': 'High-yield cassava directly harvested.',
      'price': 8.0,
      'stock': 500,
      'images': ['https://via.placeholder.com/150'],
    }
  ];

  @override
  Future<List<Map<String, dynamic>>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockProducts;
  }

  @override
  Future<List<Map<String, dynamic>>> getProductsByFarmer(String farmerId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProducts.where((p) => p['ownerId'] == farmerId).toList();
  }

  @override
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> product) async {
    await Future.delayed(const Duration(seconds: 1));
    final newProduct = {...product, 'id': 'p${DateTime.now().millisecondsSinceEpoch}'};
    _mockProducts.add(newProduct);
    return newProduct;
  }

  @override
  Future<void> updateProduct(String id, Map<String, dynamic> product) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockProducts.indexWhere((p) => p['id'] == id);
    if (index != -1) {
      _mockProducts[index] = {..._mockProducts[index], ...product};
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProducts.removeWhere((p) => p['id'] == id);
  }
}

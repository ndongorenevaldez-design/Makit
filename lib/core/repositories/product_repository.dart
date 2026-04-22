abstract class ProductRepository {
  Future<List<Map<String, dynamic>>> getProducts();
  Future<List<Map<String, dynamic>>> getProductsByFarmer(String farmerId);
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> product);
  Future<void> updateProduct(String id, Map<String, dynamic> product);
  Future<void> deleteProduct(String id);
}

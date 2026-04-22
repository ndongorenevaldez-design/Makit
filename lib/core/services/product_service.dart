import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makit/features/products/models/product_model.dart';

class ProductService {
  final CollectionReference _productCollection =
      FirebaseFirestore.instance.collection('products');

  // Add a new product to Firestore
  Future<void> addProduct(Product product) async {
    await _productCollection.add(product.toMap());
  }

  // Get stream of products, optionally filtered by ownerId
  Stream<List<Product>> getProducts({String? ownerId}) {
    Query query = _productCollection;
    if (ownerId != null) {
      query = query.where('ownerId', isEqualTo: ownerId);
    }
    return query.snapshots().map((snapshot) => snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return Product.fromMap(doc.id, data);
        }).toList());
  }

  // Fetch a product by id if exists
  Future<Product?> getProductById(String id) async {
    final doc = await _productCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      return Product.fromMap(doc.id, data);
    }
    return null;
  }

  // Update product document with new data
  Future<void> updateProduct(Product product) async {
    await _productCollection.doc(product.id).set(product.toMap());
  }

  // Delete product document by id
  Future<void> deleteProduct(String id) async {
    await _productCollection.doc(id).delete();
  }
}

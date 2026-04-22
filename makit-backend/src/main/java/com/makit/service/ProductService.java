package com.makit.service;

import com.makit.model.Product;
import com.makit.repository.ProductRepository;
import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import jakarta.persistence.EntityNotFoundException;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Business logic for product management.
 * Only farmers can create/update/delete their own products.
 */
@Stateless
public class ProductService {

    @Inject
    private ProductRepository productRepository;

    /** Get all products (public marketplace view). */
    public List<Map<String, Object>> getAllProducts() {
        return productRepository.findAll().stream()
                .map(this::toMap)
                .collect(Collectors.toList());
    }

    /** Get products listed by a specific farmer. */
    public List<Map<String, Object>> getProductsByFarmer(String farmerId) {
        return productRepository.findByOwnerId(farmerId).stream()
                .map(this::toMap)
                .collect(Collectors.toList());
    }

    /** Get a single product by ID. */
    public Map<String, Object> getProductById(String id) {
        Product product = productRepository.findById(id);
        if (product == null) throw new EntityNotFoundException("Product not found: " + id);
        return toMap(product);
    }

    /**
     * Create a new product. Only farmers can call this.
     *
     * @param farmerId  ID of the authenticated farmer (from JWT)
     * @param data      product fields from the Flutter request body
     */
    public Map<String, Object> createProduct(String farmerId, Map<String, Object> data) {
        validateProductData(data);

        Product product = new Product();
        product.setOwnerId(farmerId);
        product.setName((String) data.get("name"));
        product.setDescription((String) data.get("description"));
        product.setPrice(toDouble(data.get("price")));
        product.setStock(toInt(data.get("stock")));
        product.setImageUrl((String) data.getOrDefault("imageUrl", ""));

        return toMap(productRepository.save(product));
    }

    /**
     * Update a product. Verifies that the requester owns the product.
     *
     * @param productId ID of the product to update
     * @param farmerId  authenticated farmer's ID
     * @param data      fields to update (partial update supported)
     */
    public Map<String, Object> updateProduct(String productId, String farmerId, Map<String, Object> data) {
        Product existing = productRepository.findById(productId);
        if (existing == null) throw new EntityNotFoundException("Product not found: " + productId);
        if (!existing.getOwnerId().equals(farmerId)) {
            throw new SecurityException("You do not own this product");
        }

        if (data.containsKey("name"))        existing.setName((String) data.get("name"));
        if (data.containsKey("description")) existing.setDescription((String) data.get("description"));
        if (data.containsKey("price"))       existing.setPrice(toDouble(data.get("price")));
        if (data.containsKey("stock"))       existing.setStock(toInt(data.get("stock")));
        if (data.containsKey("imageUrl"))    existing.setImageUrl((String) data.get("imageUrl"));

        return toMap(productRepository.update(existing));
    }

    /**
     * Delete a product. Verifies that the requester owns the product.
     */
    public void deleteProduct(String productId, String farmerId) {
        Product existing = productRepository.findById(productId);
        if (existing == null) throw new EntityNotFoundException("Product not found: " + productId);
        if (!existing.getOwnerId().equals(farmerId)) {
            throw new SecurityException("You do not own this product");
        }
        productRepository.delete(productId);
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private Map<String, Object> toMap(Product p) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", p.getId());
        map.put("ownerId", p.getOwnerId());
        map.put("name", p.getName());
        map.put("description", p.getDescription());
        map.put("price", p.getPrice());
        map.put("stock", p.getStock());
        // Split comma-separated URLs into list for Flutter compatibility
        String rawUrl = p.getImageUrl();
        map.put("images", (rawUrl != null && !rawUrl.isEmpty())
                ? Arrays.asList(rawUrl.split(","))
                : List.of());
        map.put("createdAt", p.getCreatedAt() != null ? p.getCreatedAt().toString() : null);
        return map;
    }

    private void validateProductData(Map<String, Object> data) {
        if (!data.containsKey("name") || data.get("name") == null) {
            throw new IllegalArgumentException("Product name is required");
        }
        if (!data.containsKey("price") || data.get("price") == null) {
            throw new IllegalArgumentException("Product price is required");
        }
        if (!data.containsKey("stock") || data.get("stock") == null) {
            throw new IllegalArgumentException("Product stock is required");
        }
    }

    private Double toDouble(Object val) {
        if (val instanceof Number) return ((Number) val).doubleValue();
        if (val instanceof String) return Double.parseDouble((String) val);
        throw new IllegalArgumentException("Value is not a number: " + val);
    }

    private Integer toInt(Object val) {
        if (val instanceof Number) return ((Number) val).intValue();
        if (val instanceof String) return Integer.parseInt((String) val);
        throw new IllegalArgumentException("Value is not an integer: " + val);
    }
}

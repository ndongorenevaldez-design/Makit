package com.makit.repository;

import com.makit.model.Product;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.util.List;

/**
 * JPA repository for Product entity.
 * Stateless EJB with container-managed JTA transactions.
 */
@Stateless
public class ProductRepository {

    @PersistenceContext(unitName = "MakitPU")
    private EntityManager em;

    /** Persist a new product. */
    public Product save(Product product) {
        em.persist(product);
        em.flush();
        return product;
    }

    /** Update an existing product. */
    public Product update(Product product) {
        return em.merge(product);
    }

    /** Find product by primary key. Returns null if not found. */
    public Product findById(String id) {
        return em.find(Product.class, id);
    }

    /** List all products (marketplace view). */
    public List<Product> findAll() {
        return em.createNamedQuery("Product.findAll", Product.class).getResultList();
    }

    /**
     * List products owned by a specific farmer.
     *
     * @param ownerId the farmer's user ID
     */
    public List<Product> findByOwnerId(String ownerId) {
        return em.createNamedQuery("Product.findByOwnerId", Product.class)
                 .setParameter("ownerId", ownerId)
                 .getResultList();
    }

    /**
     * Partially update a product — only fields present in the provided entity are applied.
     * Caller fetches the entity first, modifies fields, then calls update().
     */
    public Product patch(String id, Product updates) {
        Product existing = em.find(Product.class, id);
        if (existing == null) {
            throw new jakarta.persistence.EntityNotFoundException("Product not found: " + id);
        }
        if (updates.getName() != null)        existing.setName(updates.getName());
        if (updates.getDescription() != null)  existing.setDescription(updates.getDescription());
        if (updates.getPrice() != null)        existing.setPrice(updates.getPrice());
        if (updates.getStock() != null)        existing.setStock(updates.getStock());
        if (updates.getImageUrl() != null)     existing.setImageUrl(updates.getImageUrl());
        return em.merge(existing);
    }

    /** Hard-delete a product. */
    public void delete(String id) {
        Product product = em.find(Product.class, id);
        if (product != null) {
            em.remove(product);
        }
    }
}

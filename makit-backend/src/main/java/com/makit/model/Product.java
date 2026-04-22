package com.makit.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * Agricultural product listed by a farmer.
 */
@Entity
@Table(name = "MAKIT_PRODUCTS")
@NamedQueries({
    @NamedQuery(name = "Product.findAll",
                query = "SELECT p FROM Product p ORDER BY p.createdAt DESC"),
    @NamedQuery(name = "Product.findByOwnerId",
                query = "SELECT p FROM Product p WHERE p.ownerId = :ownerId ORDER BY p.createdAt DESC"),
    @NamedQuery(name = "Product.findById",
                query = "SELECT p FROM Product p WHERE p.id = :id")
})
public class Product {

    @Id
    @Column(name = "id", length = 36, nullable = false, updatable = false)
    private String id;

    /** FK to MAKIT_USERS.id — stored as plain string for loose coupling */
    @Column(name = "owner_id", nullable = false, length = 36)
    private String ownerId;

    @Column(name = "name", nullable = false, length = 200)
    private String name;

    @Column(name = "description", length = 1000)
    private String description;

    @Column(name = "price", nullable = false)
    private Double price;

    @Column(name = "stock", nullable = false)
    private Integer stock;

    /** Comma-separated image URLs; parsed in the service layer */
    @Column(name = "image_url", length = 1000)
    private String imageUrl;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    // ── Lifecycle ──────────────────────────────────────────────────────────────
    @PrePersist
    protected void onCreate() {
        if (id == null) id = java.util.UUID.randomUUID().toString();
        createdAt = LocalDateTime.now();
        updatedAt = createdAt;
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // ── Getters & Setters ──────────────────────────────────────────────────────
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getOwnerId() { return ownerId; }
    public void setOwnerId(String ownerId) { this.ownerId = ownerId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Double getPrice() { return price; }
    public void setPrice(Double price) { this.price = price; }

    public Integer getStock() { return stock; }
    public void setStock(Integer stock) { this.stock = stock; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
}

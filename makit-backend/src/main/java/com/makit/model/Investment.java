package com.makit.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * Farmer investment / crowdfunding project.
 * Investors can fund a project up to its requiredCapital.
 */
@Entity
@Table(name = "MAKIT_INVESTMENTS")
@NamedQueries({
    @NamedQuery(name = "Investment.findAll",
                query = "SELECT i FROM Investment i ORDER BY i.createdAt DESC"),
    @NamedQuery(name = "Investment.findByFarmerId",
                query = "SELECT i FROM Investment i WHERE i.farmerId = :farmerId ORDER BY i.createdAt DESC"),
    @NamedQuery(name = "Investment.findById",
                query = "SELECT i FROM Investment i WHERE i.id = :id")
})
public class Investment {

    public enum Status { OPEN, FUNDED, CLOSED, CANCELLED }

    @Id
    @Column(name = "id", length = 36, nullable = false, updatable = false)
    private String id;

    /** FK to MAKIT_USERS.id (farmer) */
    @Column(name = "farmer_id", nullable = false, length = 36)
    private String farmerId;

    @Column(name = "title", nullable = false, length = 200)
    private String title;

    @Column(name = "description", length = 2000)
    private String description;

    @Column(name = "required_capital", nullable = false)
    private Double requiredCapital;

    @Column(name = "funded_capital", nullable = false)
    private Double fundedCapital = 0.0;

    @Column(name = "expected_roi")
    private Double expectedRoi;

    @Column(name = "duration_months")
    private Integer durationMonths;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private Status status = Status.OPEN;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    // ── Lifecycle ──────────────────────────────────────────────────────────────
    @PrePersist
    protected void onCreate() {
        if (id == null) id = java.util.UUID.randomUUID().toString();
        if (fundedCapital == null) fundedCapital = 0.0;
        if (status == null) status = Status.OPEN;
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

    public String getFarmerId() { return farmerId; }
    public void setFarmerId(String farmerId) { this.farmerId = farmerId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Double getRequiredCapital() { return requiredCapital; }
    public void setRequiredCapital(Double requiredCapital) { this.requiredCapital = requiredCapital; }

    public Double getFundedCapital() { return fundedCapital; }
    public void setFundedCapital(Double fundedCapital) { this.fundedCapital = fundedCapital; }

    public Double getExpectedRoi() { return expectedRoi; }
    public void setExpectedRoi(Double expectedRoi) { this.expectedRoi = expectedRoi; }

    public Integer getDurationMonths() { return durationMonths; }
    public void setDurationMonths(Integer durationMonths) { this.durationMonths = durationMonths; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
}

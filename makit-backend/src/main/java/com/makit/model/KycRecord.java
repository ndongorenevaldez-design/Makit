package com.makit.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * Know Your Customer (KYC) verification record.
 * A user submits a document; an admin reviews and approves/rejects.
 */
@Entity
@Table(name = "MAKIT_KYC_RECORDS")
@NamedQueries({
    @NamedQuery(name = "KycRecord.findByUserId",
                query = "SELECT k FROM KycRecord k WHERE k.userId = :userId ORDER BY k.submittedAt DESC"),
    @NamedQuery(name = "KycRecord.findAll",
                query = "SELECT k FROM KycRecord k ORDER BY k.submittedAt DESC"),
    @NamedQuery(name = "KycRecord.findPending",
                query = "SELECT k FROM KycRecord k WHERE k.status = com.makit.model.KycRecord.Status.PENDING")
})
public class KycRecord {

    public enum Status { PENDING, APPROVED, REJECTED }

    public enum DocumentType { NATIONAL_ID, PASSPORT, DRIVERS_LICENSE, BIRTH_CERTIFICATE }

    @Id
    @Column(name = "id", length = 36, nullable = false, updatable = false)
    private String id;

    /** FK to MAKIT_USERS.id */
    @Column(name = "user_id", nullable = false, length = 36)
    private String userId;

    @Enumerated(EnumType.STRING)
    @Column(name = "document_type", nullable = false, length = 30)
    private DocumentType documentType;

    @Column(name = "document_number", nullable = false, length = 100)
    private String documentNumber;

    /** Path or URL to the uploaded document image */
    @Column(name = "document_image_url", length = 500)
    private String documentImageUrl;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private Status status = Status.PENDING;

    @Column(name = "reviewer_notes", length = 500)
    private String reviewerNotes;

    @Column(name = "submitted_at", nullable = false, updatable = false)
    private LocalDateTime submittedAt;

    @Column(name = "reviewed_at")
    private LocalDateTime reviewedAt;

    // ── Lifecycle ──────────────────────────────────────────────────────────────
    @PrePersist
    protected void onCreate() {
        if (id == null) id = java.util.UUID.randomUUID().toString();
        if (status == null) status = Status.PENDING;
        submittedAt = LocalDateTime.now();
    }

    // ── Getters & Setters ──────────────────────────────────────────────────────
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public DocumentType getDocumentType() { return documentType; }
    public void setDocumentType(DocumentType documentType) { this.documentType = documentType; }

    public String getDocumentNumber() { return documentNumber; }
    public void setDocumentNumber(String documentNumber) { this.documentNumber = documentNumber; }

    public String getDocumentImageUrl() { return documentImageUrl; }
    public void setDocumentImageUrl(String documentImageUrl) { this.documentImageUrl = documentImageUrl; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public String getReviewerNotes() { return reviewerNotes; }
    public void setReviewerNotes(String reviewerNotes) { this.reviewerNotes = reviewerNotes; }

    public LocalDateTime getSubmittedAt() { return submittedAt; }

    public LocalDateTime getReviewedAt() { return reviewedAt; }
    public void setReviewedAt(LocalDateTime reviewedAt) { this.reviewedAt = reviewedAt; }
}

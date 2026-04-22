package com.makit.repository;

import com.makit.model.User;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.NoResultException;
import jakarta.persistence.PersistenceContext;
import java.util.List;
import java.util.Optional;

/**
 * JPA repository for User entity.
 * Stateless EJB — participates in container-managed transactions (JTA).
 */
@Stateless
public class UserRepository {

    @PersistenceContext(unitName = "MakitPU")
    private EntityManager em;

    /** Persist a new user (auto-assigns UUID and timestamps via @PrePersist). */
    public User save(User user) {
        em.persist(user);
        em.flush();
        return user;
    }

    /** Merge (update) an existing user. */
    public User update(User user) {
        return em.merge(user);
    }

    /** Find user by primary key. Returns null if not found. */
    public User findById(String id) {
        return em.find(User.class, id);
    }

    /** Find user by email. Returns Optional to avoid null checks in service layer. */
    public Optional<User> findByEmail(String email) {
        try {
            User user = em.createNamedQuery("User.findByEmail", User.class)
                          .setParameter("email", email)
                          .getSingleResult();
            return Optional.of(user);
        } catch (NoResultException e) {
            return Optional.empty();
        }
    }

    /** Check whether an email address is already registered. */
    public boolean existsByEmail(String email) {
        Long count = em.createQuery(
                "SELECT COUNT(u) FROM User u WHERE u.email = :email", Long.class)
                .setParameter("email", email)
                .getSingleResult();
        return count > 0;
    }

    /** Retrieve all users (for admin dashboard). */
    public List<User> findAll() {
        return em.createNamedQuery("User.findAll", User.class).getResultList();
    }

    /** Hard-delete a user by ID (use with caution). */
    public void delete(String id) {
        User user = em.find(User.class, id);
        if (user != null) {
            em.remove(user);
        }
    }
}

package com.makit.repository;

import com.makit.model.Investment;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityNotFoundException;
import jakarta.persistence.PersistenceContext;
import java.util.List;

/**
 * JPA repository for Investment (crowdfunding project) entity.
 * Stateless EJB with container-managed JTA transactions.
 */
@Stateless
public class InvestmentRepository {

    @PersistenceContext(unitName = "MakitPU")
    private EntityManager em;

    /** Persist a new investment project. */
    public Investment save(Investment investment) {
        em.persist(investment);
        em.flush();
        return investment;
    }

    /** Merge an updated investment. */
    public Investment update(Investment investment) {
        return em.merge(investment);
    }

    /** Find by primary key. Returns null if not found. */
    public Investment findById(String id) {
        return em.find(Investment.class, id);
    }

    /** List all open investment projects. */
    public List<Investment> findAll() {
        return em.createNamedQuery("Investment.findAll", Investment.class).getResultList();
    }

    /** List investment projects by farmer. */
    public List<Investment> findByFarmerId(String farmerId) {
        return em.createNamedQuery("Investment.findByFarmerId", Investment.class)
                 .setParameter("farmerId", farmerId)
                 .getResultList();
    }

    /**
     * Add funding amount to an existing investment project.
     * This method is called within a JTA transaction so the update is atomic.
     *
     * @param projectId ID of the investment project
     * @param amount    amount to add to fundedCapital
     * @return updated Investment entity
     * @throws EntityNotFoundException if the project does not exist
     * @throws IllegalStateException   if the project is no longer OPEN
     */
    public Investment addFunding(String projectId, double amount) {
        Investment investment = em.find(Investment.class, projectId);
        if (investment == null) {
            throw new EntityNotFoundException("Investment project not found: " + projectId);
        }
        if (investment.getStatus() != Investment.Status.OPEN) {
            throw new IllegalStateException("Investment project is not open for funding: " + projectId);
        }

        double newFunded = investment.getFundedCapital() + amount;
        investment.setFundedCapital(newFunded);

        // Auto-close project when fully funded
        if (newFunded >= investment.getRequiredCapital()) {
            investment.setStatus(Investment.Status.FUNDED);
        }

        return em.merge(investment);
    }

    /** Delete an investment project. */
    public void delete(String id) {
        Investment investment = em.find(Investment.class, id);
        if (investment != null) {
            em.remove(investment);
        }
    }
}

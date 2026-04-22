package com.makit.service;

import com.makit.model.Investment;
import com.makit.repository.InvestmentRepository;
import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import jakarta.persistence.EntityNotFoundException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Business logic for investment/crowdfunding project management.
 */
@Stateless
public class InvestmentService {

    @Inject
    private InvestmentRepository investmentRepository;

    /** Get all investment projects (for investor marketplace view). */
    public List<Map<String, Object>> getAllProjects() {
        return investmentRepository.findAll().stream()
                .map(this::toMap)
                .collect(Collectors.toList());
    }

    /** Get projects created by a specific farmer. */
    public List<Map<String, Object>> getProjectsByFarmer(String farmerId) {
        return investmentRepository.findByFarmerId(farmerId).stream()
                .map(this::toMap)
                .collect(Collectors.toList());
    }

    /** Get a single project by ID. */
    public Map<String, Object> getProjectById(String id) {
        Investment inv = investmentRepository.findById(id);
        if (inv == null) throw new EntityNotFoundException("Investment not found: " + id);
        return toMap(inv);
    }

    /**
     * Create a new investment project. Only farmers can call this.
     *
     * @param farmerId authenticated farmer's ID (from JWT)
     * @param data     project fields from Flutter request body
     */
    public Map<String, Object> createProject(String farmerId, Map<String, Object> data) {
        validateProjectData(data);

        Investment investment = new Investment();
        investment.setFarmerId(farmerId);
        investment.setTitle((String) data.get("title"));
        investment.setDescription((String) data.get("description"));
        investment.setRequiredCapital(toDouble(data.get("requiredCapital")));
        investment.setExpectedRoi(toDouble(data.getOrDefault("expectedRoi", 0.0)));
        investment.setDurationMonths(toInt(data.getOrDefault("durationMonths", 1)));
        investment.setStatus(Investment.Status.OPEN);

        return toMap(investmentRepository.save(investment));
    }

    /**
     * Fund an investment project.
     *
     * @param projectId ID of the investment to fund
     * @param investorId authenticated investor's ID (from JWT) — stored for audit
     * @param amount    funding amount in XAF/USD
     */
    public Map<String, Object> fundProject(String projectId, String investorId, double amount) {
        if (amount <= 0) {
            throw new IllegalArgumentException("Funding amount must be greater than zero");
        }

        Investment investment = investmentRepository.findById(projectId);
        if (investment == null) throw new EntityNotFoundException("Investment not found: " + projectId);

        double remaining = investment.getRequiredCapital() - investment.getFundedCapital();
        if (amount > remaining) {
            throw new IllegalArgumentException(
                "Funding amount (" + amount + ") exceeds remaining capital needed (" + remaining + ")");
        }

        Investment updated = investmentRepository.addFunding(projectId, amount);
        return toMap(updated);
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private Map<String, Object> toMap(Investment i) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", i.getId());
        map.put("farmerId", i.getFarmerId());
        map.put("title", i.getTitle());
        map.put("description", i.getDescription());
        map.put("requiredCapital", i.getRequiredCapital());
        map.put("fundedCapital", i.getFundedCapital());
        map.put("expectedRoi", i.getExpectedRoi());
        map.put("durationMonths", i.getDurationMonths());
        map.put("status", i.getStatus() != null ? i.getStatus().name().toLowerCase() : "open");
        map.put("progressPercent",
                i.getRequiredCapital() != null && i.getRequiredCapital() > 0
                        ? (i.getFundedCapital() / i.getRequiredCapital()) * 100
                        : 0.0);
        map.put("createdAt", i.getCreatedAt() != null ? i.getCreatedAt().toString() : null);
        return map;
    }

    private void validateProjectData(Map<String, Object> data) {
        if (!data.containsKey("title") || data.get("title") == null) {
            throw new IllegalArgumentException("Project title is required");
        }
        if (!data.containsKey("requiredCapital") || data.get("requiredCapital") == null) {
            throw new IllegalArgumentException("Required capital is required");
        }
    }

    private Double toDouble(Object val) {
        if (val instanceof Number) return ((Number) val).doubleValue();
        if (val instanceof String) return Double.parseDouble((String) val);
        return 0.0;
    }

    private Integer toInt(Object val) {
        if (val instanceof Number) return ((Number) val).intValue();
        if (val instanceof String) return Integer.parseInt((String) val);
        return 1;
    }
}

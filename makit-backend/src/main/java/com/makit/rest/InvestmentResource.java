package com.makit.rest;

import com.makit.security.Secured;
import com.makit.service.InvestmentService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.Context;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.core.SecurityContext;

import java.util.List;
import java.util.Map;

/**
 * Investment REST resource.
 *
 * Endpoints:
 *   GET  /api/investments                     — list all projects (public)
 *   GET  /api/investments?farmerId={id}       — list by farmer (public)
 *   GET  /api/investments/{id}                — get project detail (public)
 *   POST /api/investments                     — create project (FARMER only)
 *   POST /api/investments/{id}/fund           — fund a project (authenticated)
 */
@Path("/investments")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class InvestmentResource {

    @Inject
    private InvestmentService investmentService;

    // ── GET /investments ──────────────────────────────────────────────────────
    @GET
    public Response getProjects(@QueryParam("farmerId") String farmerId) {
        try {
            List<Map<String, Object>> projects = (farmerId != null && !farmerId.isBlank())
                    ? investmentService.getProjectsByFarmer(farmerId)
                    : investmentService.getAllProjects();
            return Response.ok(Map.of("projects", projects, "total", projects.size())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── GET /investments/{id} ─────────────────────────────────────────────────
    @GET
    @Path("/{id}")
    public Response getProjectById(@PathParam("id") String id) {
        try {
            return Response.ok(investmentService.getProjectById(id)).build();
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── POST /investments ─────────────────────────────────────────────────────
    /**
     * Create a new investment project (only farmers).
     *
     * Request body:
     * {
     *   "title": "2 Hectares Maize",
     *   "description": "...",
     *   "requiredCapital": 1000.0,
     *   "expectedRoi": 25.0,
     *   "durationMonths": 4
     * }
     */
    @POST
    @Secured({"FARMER"})
    public Response createProject(Map<String, Object> body,
                                  @Context SecurityContext securityContext) {
        try {
            if (!securityContext.isUserInRole("FARMER")) {
                return Response.status(Response.Status.FORBIDDEN)
                        .entity(Map.of("error", "Only farmers can create investment projects")).build();
            }
            String farmerId = securityContext.getUserPrincipal().getName();
            Map<String, Object> project = investmentService.createProject(farmerId, body);
            return Response.status(Response.Status.CREATED).entity(project).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── POST /investments/{id}/fund ───────────────────────────────────────────
    /**
     * Fund an open investment project.
     *
     * Request body: { "amount": 250.0 }
     * Response:     updated investment object with new fundedCapital and progressPercent
     */
    @POST
    @Path("/{id}/fund")
    @Secured
    public Response fundProject(@PathParam("id") String id,
                                Map<String, Object> body,
                                @Context SecurityContext securityContext) {
        try {
            Object rawAmount = body.get("amount");
            if (rawAmount == null) {
                return Response.status(Response.Status.BAD_REQUEST)
                        .entity(Map.of("error", "amount is required")).build();
            }
            double amount = ((Number) rawAmount).doubleValue();
            String investorId = securityContext.getUserPrincipal().getName();

            Map<String, Object> updated = investmentService.fundProject(id, investorId, amount);
            return Response.ok(updated).build();
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (IllegalArgumentException | IllegalStateException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }
}

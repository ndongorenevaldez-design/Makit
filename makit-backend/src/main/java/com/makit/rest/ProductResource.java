package com.makit.rest;

import com.makit.security.Secured;
import com.makit.service.ProductService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.Context;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.core.SecurityContext;

import java.util.List;
import java.util.Map;

/**
 * Product REST resource.
 *
 * Endpoints:
 *   GET    /api/products                      — list all products (public)
 *   GET    /api/products?farmerId={id}        — list by farmer (public)
 *   GET    /api/products/{id}                 — get product detail (public)
 *   POST   /api/products                      — create product (FARMER only)
 *   PUT    /api/products/{id}                 — full update (owner only)
 *   DELETE /api/products/{id}                 — delete (owner only)
 */
@Path("/products")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class ProductResource {

    @Inject
    private ProductService productService;

    // ── GET /products ─────────────────────────────────────────────────────────
    @GET
    public Response getProducts(@QueryParam("farmerId") String farmerId) {
        try {
            List<Map<String, Object>> products = (farmerId != null && !farmerId.isBlank())
                    ? productService.getProductsByFarmer(farmerId)
                    : productService.getAllProducts();
            return Response.ok(Map.of("products", products, "total", products.size())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── GET /products/{id} ────────────────────────────────────────────────────
    @GET
    @Path("/{id}")
    public Response getProductById(@PathParam("id") String id) {
        try {
            return Response.ok(productService.getProductById(id)).build();
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── POST /products ────────────────────────────────────────────────────────
    @POST
    @Secured({"FARMER"})
    public Response createProduct(Map<String, Object> body,
                                  @Context SecurityContext securityContext) {
        try {
            // The security filter enforces @Secured but we double-check role here
            if (!securityContext.isUserInRole("FARMER")) {
                return Response.status(Response.Status.FORBIDDEN)
                        .entity(Map.of("error", "Only farmers can create products")).build();
            }
            String farmerId = securityContext.getUserPrincipal().getName();
            Map<String, Object> product = productService.createProduct(farmerId, body);
            return Response.status(Response.Status.CREATED).entity(product).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── PUT /products/{id} ────────────────────────────────────────────────────
    @PUT
    @Path("/{id}")
    @Secured
    public Response updateProduct(@PathParam("id") String id,
                                  Map<String, Object> body,
                                  @Context SecurityContext securityContext) {
        try {
            String farmerId = securityContext.getUserPrincipal().getName();
            Map<String, Object> updated = productService.updateProduct(id, farmerId, body);
            return Response.ok(updated).build();
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (SecurityException e) {
            return Response.status(Response.Status.FORBIDDEN)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    // ── DELETE /products/{id} ─────────────────────────────────────────────────
    @DELETE
    @Path("/{id}")
    @Secured
    public Response deleteProduct(@PathParam("id") String id,
                                  @Context SecurityContext securityContext) {
        try {
            String farmerId = securityContext.getUserPrincipal().getName();
            productService.deleteProduct(id, farmerId);
            return Response.noContent().build(); // 204
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (SecurityException e) {
            return Response.status(Response.Status.FORBIDDEN)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }
}

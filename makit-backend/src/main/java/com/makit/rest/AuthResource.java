package com.makit.rest;

import com.makit.security.Secured;
import com.makit.service.AuthService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.Context;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.core.SecurityContext;

import java.util.Map;

/**
 * Authentication REST resource.
 *
 * Endpoints:
 *   POST  /api/auth/register  — create account
 *   POST  /api/auth/login     — authenticate and get JWT
 *   GET   /api/auth/me        — get current user's profile (secured)
 */
@Path("/auth")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class AuthResource {

    @Inject
    private AuthService authService;

    // ── POST /auth/register ───────────────────────────────────────────────────
    /**
     * Register a new user.
     *
     * Request body:
     * {
     *   "fullName": "John Farmer",
     *   "email": "john@makit.com",
     *   "password": "securePass123",
     *   "role": "FARMER",          ← FARMER | CUSTOMER | ADMIN
     *   "phone": "+237612345678"   ← optional
     * }
     *
     * Response 201:
     * {
     *   "token": "<jwt>",
     *   "user": { "id": "...", "email": "...", "role": "farmer", ... }
     * }
     */
    @POST
    @Path("/register")
    public Response register(Map<String, Object> body) {
        try {
            String fullName = (String) body.get("fullName");
            String email    = (String) body.get("email");
            String password = (String) body.get("password");
            String role     = (String) body.getOrDefault("role", "CUSTOMER");
            String phone    = (String) body.getOrDefault("phone", null);

            if (email == null || password == null || fullName == null) {
                return Response.status(Response.Status.BAD_REQUEST)
                        .entity(Map.of("error", "fullName, email and password are required"))
                        .build();
            }

            Map<String, Object> result = authService.register(fullName, email, password, role, phone);
            return Response.status(Response.Status.CREATED).entity(result).build();

        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.CONFLICT)
                    .entity(Map.of("error", e.getMessage()))
                    .build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", "Registration failed: " + e.getMessage()))
                    .build();
        }
    }

    // ── POST /auth/login ──────────────────────────────────────────────────────
    /**
     * Login with email and password.
     *
     * Request body:  { "email": "...", "password": "..." }
     * Response 200:  { "token": "<jwt>", "user": { ... } }
     * Response 401:  { "error": "Invalid email or password" }
     */
    @POST
    @Path("/login")
    public Response login(Map<String, Object> body) {
        try {
            String email    = (String) body.get("email");
            String password = (String) body.get("password");

            if (email == null || password == null) {
                return Response.status(Response.Status.BAD_REQUEST)
                        .entity(Map.of("error", "email and password are required"))
                        .build();
            }

            Map<String, Object> result = authService.login(email, password);
            return Response.ok(result).build();

        } catch (SecurityException e) {
            return Response.status(Response.Status.UNAUTHORIZED)
                    .entity(Map.of("error", e.getMessage()))
                    .build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", "Login failed: " + e.getMessage()))
                    .build();
        }
    }

    // ── GET /auth/me ──────────────────────────────────────────────────────────
    /**
     * Get the currently authenticated user's profile.
     * Requires: Authorization: Bearer <token>
     *
     * Response 200: { "id": "...", "email": "...", "role": "...", ... }
     */
    @GET
    @Path("/me")
    @Secured
    public Response getCurrentUser(@Context SecurityContext securityContext) {
        try {
            String userId = securityContext.getUserPrincipal().getName();
            Map<String, Object> profile = authService.getProfile(userId);
            return Response.ok(profile).build();
        } catch (jakarta.persistence.EntityNotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(Map.of("error", e.getMessage()))
                    .build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", "Failed to load profile: " + e.getMessage()))
                    .build();
        }
    }

    // ── POST /auth/logout ─────────────────────────────────────────────────────
    /**
     * Logout is handled client-side (delete stored JWT).
     * This endpoint exists for future server-side token blacklisting.
     */
    @POST
    @Path("/logout")
    @Secured
    public Response logout() {
        // JWT is stateless — client simply discards the token.
        // In the future: add token to a blacklist table here.
        return Response.ok(Map.of("message", "Logged out successfully")).build();
    }
}

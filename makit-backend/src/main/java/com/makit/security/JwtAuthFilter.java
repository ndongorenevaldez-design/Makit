package com.makit.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import jakarta.annotation.Priority;
import jakarta.inject.Inject;
import jakarta.ws.rs.Priorities;
import jakarta.ws.rs.container.ContainerRequestContext;
import jakarta.ws.rs.container.ContainerRequestFilter;
import jakarta.ws.rs.core.HttpHeaders;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.core.SecurityContext;
import jakarta.ws.rs.ext.Provider;

import java.io.IOException;
import java.security.Principal;

/**
 * JWT authentication filter.
 *
 * Intercepts every request on methods/classes annotated with @Secured.
 * Validates the Bearer token and injects a SecurityContext so that
 * resource methods can call securityContext.getUserPrincipal() and
 * securityContext.isUserInRole("FARMER") etc.
 */
@Provider
@Secured
@Priority(Priorities.AUTHENTICATION)
public class JwtAuthFilter implements ContainerRequestFilter {

    private static final String BEARER_PREFIX = "Bearer ";

    @Inject
    private JwtUtil jwtUtil;

    @Override
    public void filter(ContainerRequestContext requestContext) throws IOException {

        String authHeader = requestContext.getHeaderString(HttpHeaders.AUTHORIZATION);

        // ── 1. Check header presence ─────────────────────────────────────────
        if (authHeader == null || !authHeader.startsWith(BEARER_PREFIX)) {
            abortUnauthorized(requestContext, "Authorization header missing or malformed");
            return;
        }

        String token = authHeader.substring(BEARER_PREFIX.length()).trim();

        // ── 2. Validate token ─────────────────────────────────────────────────
        Claims claims;
        try {
            claims = jwtUtil.validateToken(token);
        } catch (JwtException e) {
            abortUnauthorized(requestContext, "Invalid or expired token: " + e.getMessage());
            return;
        }

        final String userId = claims.getSubject();
        final String role   = (String) claims.get("role");
        final String email  = (String) claims.get("email");

        // ── 3. Inject SecurityContext ─────────────────────────────────────────
        requestContext.setSecurityContext(new SecurityContext() {
            @Override
            public Principal getUserPrincipal() {
                return () -> userId;   // principal name = userId
            }

            @Override
            public boolean isUserInRole(String checkRole) {
                return checkRole != null && checkRole.equalsIgnoreCase(role);
            }

            @Override
            public boolean isSecure() {
                return requestContext.getUriInfo().getRequestUri().getScheme().equals("https");
            }

            @Override
            public String getAuthenticationScheme() {
                return "Bearer";
            }
        });

        // Store email and role as request properties for convenience
        requestContext.setProperty("userId", userId);
        requestContext.setProperty("role", role);
        requestContext.setProperty("email", email);
    }

    private void abortUnauthorized(ContainerRequestContext ctx, String message) {
        ctx.abortWith(Response.status(Response.Status.UNAUTHORIZED)
                .entity("{\"error\":\"" + message + "\"}")
                .type("application/json")
                .build());
    }
}

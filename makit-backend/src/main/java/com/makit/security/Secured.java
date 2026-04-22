package com.makit.security;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import jakarta.ws.rs.NameBinding;

/**
 * Name-binding annotation used to mark JAX-RS resource methods
 * (or entire resource classes) that require a valid JWT in the
 * Authorization header.
 *
 * Usage:
 *   @GET
 *   @Secured          ← only authenticated users can call this
 *   @Produces(MediaType.APPLICATION_JSON)
 *   public Response getProfile() { ... }
 *
 *   @Secured({"ADMIN"})  ← only admins (role enforcement done in JwtAuthFilter)
 */
@NameBinding
@Retention(RetentionPolicy.RUNTIME)
@Target({ElementType.TYPE, ElementType.METHOD})
public @interface Secured {
    /** Optional: restrict to specific roles. Empty = any authenticated role. */
    String[] value() default {};
}

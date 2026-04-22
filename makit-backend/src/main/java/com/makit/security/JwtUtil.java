package com.makit.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import jakarta.enterprise.context.ApplicationScoped;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT utility: creates and validates HMAC-SHA256 signed tokens.
 *
 * ⚠️  DEVELOPMENT: The secret key is hardcoded here.
 *     In production, load it from a GlassFish system property or a vault:
 *       System.getProperty("makit.jwt.secret")
 */
@ApplicationScoped
public class JwtUtil {

    // ── MUST be at least 256 bits for HS256 ──────────────────────────────────
    // Change this value before going to production!
    private static final String SECRET_STRING =
            "MakitSecretKey2024_ChangeBeforeProd_MustBe256Bits!";

    private static final long TOKEN_VALIDITY_MS = 24 * 60 * 60 * 1000L; // 24 hours

    private final SecretKey secretKey;

    public JwtUtil() {
        // Derive a key from our secret string using HMAC-SHA256
        byte[] keyBytes = SECRET_STRING.getBytes(StandardCharsets.UTF_8);
        this.secretKey = Keys.hmacShaKeyFor(keyBytes);
    }

    /**
     * Generate a JWT token for an authenticated user.
     *
     * @param userId user's UUID
     * @param email  user's email
     * @param role   user's role (FARMER, CUSTOMER, ADMIN)
     * @return signed JWT string
     */
    public String generateToken(String userId, String email, String role) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("userId", userId);
        claims.put("email", email);
        claims.put("role", role);

        Date now = new Date();
        Date expiry = new Date(now.getTime() + TOKEN_VALIDITY_MS);

        return Jwts.builder()
                .setClaims(claims)
                .setSubject(userId)
                .setIssuedAt(now)
                .setExpiration(expiry)
                .setIssuer("makit-backend")
                .signWith(secretKey, SignatureAlgorithm.HS256)
                .compact();
    }

    /**
     * Validate a JWT token and return its claims.
     *
     * @param token raw JWT string (without "Bearer " prefix)
     * @return parsed Claims
     * @throws io.jsonwebtoken.JwtException if the token is invalid or expired
     */
    public Claims validateToken(String token) {
        return Jwts.parser()
                .verifyWith(secretKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    /**
     * Extract the userId (subject) from a token — does NOT validate expiry.
     * Use validateToken() for full validation.
     */
    public String extractUserId(String token) {
        return validateToken(token).getSubject();
    }

    /**
     * Extract the role claim from a token.
     */
    public String extractRole(String token) {
        return (String) validateToken(token).get("role");
    }

    /**
     * Check if a token is expired without throwing an exception.
     */
    public boolean isTokenExpired(String token) {
        try {
            Claims claims = validateToken(token);
            return claims.getExpiration().before(new Date());
        } catch (Exception e) {
            return true;
        }
    }
}

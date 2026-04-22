package com.makit.service;

import com.makit.model.User;
import com.makit.repository.UserRepository;
import com.makit.security.JwtUtil;
import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import org.mindrot.jbcrypt.BCrypt;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/**
 * Authentication service: registration, login, password hashing, JWT issuance.
 * Uses BCrypt for password hashing and JwtUtil for token generation.
 */
@Stateless
public class AuthService {

    @Inject
    private UserRepository userRepository;

    @Inject
    private JwtUtil jwtUtil;

    // ── Cost factor for BCrypt (10–12 is recommended for prod) ───────────────
    private static final int BCRYPT_ROUNDS = 12;

    /**
     * Register a new user.
     *
     * @param fullName user's display name
     * @param email    unique email address
     * @param password raw password (will be hashed)
     * @param role     FARMER | CUSTOMER | ADMIN
     * @param phone    optional phone number
     * @return map containing the JWT token and user profile
     * @throws IllegalArgumentException if email is already taken or role is invalid
     */
    public Map<String, Object> register(String fullName,
                                        String email,
                                        String password,
                                        String role,
                                        String phone) {

        // Validate email uniqueness
        if (userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException("Email already registered: " + email);
        }

        // Validate role
        User.Role userRole;
        try {
            userRole = User.Role.valueOf(role.toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid role: " + role + ". Valid: FARMER, CUSTOMER, ADMIN");
        }

        // Build user entity
        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email.toLowerCase().trim());
        user.setPasswordHash(BCrypt.hashpw(password, BCrypt.gensalt(BCRYPT_ROUNDS)));
        user.setRole(userRole);
        user.setPhone(phone);

        User saved = userRepository.save(user);

        // Issue JWT
        String token = jwtUtil.generateToken(saved.getId(), saved.getEmail(), saved.getRole().name());
        return buildAuthResponse(token, saved);
    }

    /**
     * Login with email and password.
     *
     * @param email    user's email
     * @param password raw password
     * @return map containing the JWT token and user profile
     * @throws SecurityException if credentials are invalid
     */
    public Map<String, Object> login(String email, String password) {
        Optional<User> optUser = userRepository.findByEmail(email.toLowerCase().trim());

        if (optUser.isEmpty()) {
            throw new SecurityException("Invalid email or password");
        }

        User user = optUser.get();

        if (!BCrypt.checkpw(password, user.getPasswordHash())) {
            throw new SecurityException("Invalid email or password");
        }

        String token = jwtUtil.generateToken(user.getId(), user.getEmail(), user.getRole().name());
        return buildAuthResponse(token, user);
    }

    /**
     * Get the user profile for an authenticated user by their ID.
     *
     * @param userId the user's UUID (from JWT subject)
     * @return the user's public profile map
     * @throws jakarta.persistence.EntityNotFoundException if user doesn't exist
     */
    public Map<String, Object> getProfile(String userId) {
        User user = userRepository.findById(userId);
        if (user == null) {
            throw new jakarta.persistence.EntityNotFoundException("User not found: " + userId);
        }
        return toPublicProfile(user);
    }

    // ── Private helpers ───────────────────────────────────────────────────────

    private Map<String, Object> buildAuthResponse(String token, User user) {
        Map<String, Object> response = new HashMap<>();
        response.put("token", token);
        response.put("user", toPublicProfile(user));
        return response;
    }

    private Map<String, Object> toPublicProfile(User user) {
        Map<String, Object> profile = new HashMap<>();
        profile.put("id", user.getId());
        profile.put("email", user.getEmail());
        profile.put("fullName", user.getFullName());
        profile.put("phone", user.getPhone());
        profile.put("role", user.getRole().name().toLowerCase());
        profile.put("profileImageUrl", user.getProfileImageUrl());
        profile.put("createdAt", user.getCreatedAt() != null ? user.getCreatedAt().toString() : null);
        return profile;
    }
}

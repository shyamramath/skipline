package com.java.homemanagementapi.service;

import com.java.homemanagementapi.model.MobileSession;
import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.repository.MobileSessionRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Collections;
import java.util.HexFormat;
import java.util.Optional;
import java.util.Set;

/** Swaps a Google sign-in for our own token, which the mobile app sends with each request. */
@Service
public class MobileAuthService {

    public record SignIn(String token, User user) {}

    private static final Set<String> GOOGLE_ISSUERS = Set.of("https://accounts.google.com", "accounts.google.com");
    private static final Duration LIFETIME = Duration.ofDays(60);

    private final SecureRandom random = new SecureRandom();
    private final JwtDecoder googleTokenDecoder;
    private final MobileSessionRepository sessions;
    private final UserAccountService accounts;
    private final Set<String> clientIds;

    public MobileAuthService(JwtDecoder googleTokenDecoder, MobileSessionRepository sessions,
                             UserAccountService accounts,
                             @Value("${google.sign-in.client-ids}") Set<String> clientIds) {
        this.googleTokenDecoder = googleTokenDecoder;
        this.sessions = sessions;
        this.accounts = accounts;
        this.clientIds = clientIds;
    }

    /** @throws JwtException if Google didn't issue this token for one of our apps, or it has expired */
    public SignIn signIn(String googleIdToken) {
        // The decoder checks Google's signature and the expiry time
        Jwt profile = googleTokenDecoder.decode(googleIdToken);
        // Without the audience check, a token from any other app that uses Google login would work here
        if (!GOOGLE_ISSUERS.contains(profile.getClaimAsString("iss"))
                || profile.getAudience() == null
                || Collections.disjoint(profile.getAudience(), clientIds)
                || !Boolean.TRUE.equals(profile.getClaimAsBoolean("email_verified"))) {
            throw new JwtException("Token was not issued for this app");
        }

        User user = accounts.saveGoogleUser(profile.getClaims());
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);

        Instant now = Instant.now();
        sessions.deleteByExpiresAtBefore(now);
        sessions.save(new MobileSession(hash(token), user, now.plus(LIFETIME)));
        return new SignIn(token, user);
    }

    public Optional<User> findUser(String token) {
        return sessions.findByTokenHash(hash(token))
                .filter(session -> session.getExpiresAt().isAfter(Instant.now()))
                .map(MobileSession::getUser);
    }

    public void signOut(String token) {
        sessions.deleteByTokenHash(hash(token));
    }

    private static String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}

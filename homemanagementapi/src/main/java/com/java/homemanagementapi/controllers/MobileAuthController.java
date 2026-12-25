package com.java.homemanagementapi.controllers;

import com.java.homemanagementapi.config.MobileTokenFilter;
import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.service.MobileAuthService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/auth/mobile")
public class MobileAuthController {

    private static final Logger log = LoggerFactory.getLogger(MobileAuthController.class);

    public record GoogleSignInRequest(String idToken) {}

    public record SignInResponse(String token, String email, String name, String picture, String phoneNumber) {}

    private final MobileAuthService mobileAuth;

    public MobileAuthController(MobileAuthService mobileAuth) {
        this.mobileAuth = mobileAuth;
    }

    @PostMapping("/google")
    public ResponseEntity<?> signIn(@RequestBody GoogleSignInRequest request) {
        if (request.idToken() == null || request.idToken().isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "idToken is required"));
        }
        try {
            MobileAuthService.SignIn signIn = mobileAuth.signIn(request.idToken());
            User user = signIn.user();
            return ResponseEntity.ok(new SignInResponse(signIn.token(), user.getEmail(), user.getName(),
                    user.getPicture(), user.getPhoneNumber()));
        } catch (JwtException e) {
            log.warn("Mobile sign-in rejected: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("error", "Google sign-in failed"));
        }
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> signOut(
            @RequestHeader(name = HttpHeaders.AUTHORIZATION, required = false) String authorization) {
        String token = MobileTokenFilter.tokenFrom(authorization);
        if (token != null) mobileAuth.signOut(token);
        return ResponseEntity.noContent().build();
    }
}

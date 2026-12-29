package com.java.homemanagementapi.controllers;

import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.repository.UserRepository;
import com.java.homemanagementapi.service.AccountDeletionService;
import com.java.homemanagementapi.service.InspectionNotificationService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/user")
public class UserController {

    private final UserRepository userRepository;
    private final AccountDeletionService accountDeletion;
    private final InspectionNotificationService notifications;

    public UserController(UserRepository userRepository, AccountDeletionService accountDeletion,
                          InspectionNotificationService notifications) {
        this.userRepository = userRepository;
        this.accountDeletion = accountDeletion;
        this.notifications = notifications;
    }

    /** Permanently deletes the caller's own account. */
    @DeleteMapping
    public ResponseEntity<Void> deleteAccount(@AuthenticationPrincipal OAuth2User principal,
                                              HttpServletRequest request) {
        accountDeletion.delete(principal.getAttribute("email"))
                .ifPresent(notifications::sendAccountDeleted);

        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/phone")
    public ResponseEntity<?> updatePhone(
            @AuthenticationPrincipal OAuth2User principal,
            @RequestBody Map<String, String> body) {

        String phone = body.get("phoneNumber");
        if (phone == null || phone.isBlank()) {
            return ResponseEntity.badRequest().body("Phone number is required.");
        }

        String email = principal.getAttribute("email");
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        user.setPhoneNumber(phone.trim());
        userRepository.save(user);

        return ResponseEntity.ok(Map.of("message", "Phone number updated successfully."));
    }
}

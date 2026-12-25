package com.java.homemanagementapi.service;

import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.util.Map;

/** Creates or updates our user from a Google profile, for both the website and the mobile app. */
@Service
public class UserAccountService {

    private final UserRepository userRepository;

    public UserAccountService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public User saveGoogleUser(Map<String, Object> profile) {
        String googleId = (String) profile.get("sub");
        User user = userRepository.findByGoogleId(googleId).orElseGet(User::new);
        user.setGoogleId(googleId);
        user.setEmail((String) profile.get("email"));
        user.setName((String) profile.get("name"));
        user.setGivenName((String) profile.get("given_name"));
        user.setFamilyName((String) profile.get("family_name"));
        user.setPicture((String) profile.get("picture"));
        user.setEmailVerified((Boolean) profile.get("email_verified"));
        user.setLocale((String) profile.get("locale"));
        return userRepository.save(user);
    }
}

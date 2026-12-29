package com.java.homemanagementapi.service;

import com.java.homemanagementapi.model.Inspection;
import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.repository.HomeRepository;
import com.java.homemanagementapi.repository.InspectionRepository;
import com.java.homemanagementapi.repository.MobileSessionRepository;
import com.java.homemanagementapi.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/** Permanently deletes a user, keeping their inspections as records that no longer say whose they were. */
@Service
public class AccountDeletionService {

    private static final ZoneId BUSINESS_ZONE = ZoneId.of("America/Chicago");

    private final UserRepository users;
    private final HomeRepository homes;
    private final InspectionRepository inspections;
    private final MobileSessionRepository sessions;

    public AccountDeletionService(UserRepository users, HomeRepository homes,
                                  InspectionRepository inspections, MobileSessionRepository sessions) {
        this.users = users;
        this.homes = homes;
        this.inspections = inspections;
        this.sessions = sessions;
    }

    /** @return the visits that were cancelled, or empty if there is no such user */
    @Transactional
    public Optional<List<Inspection>> delete(String email) {
        Optional<User> found = users.findByEmail(email);
        if (found.isEmpty()) return Optional.empty();
        User user = found.get();

        // A home can't be deleted while any inspection, even another user's, still points to it
        inspections.findByHomeUserEmail(email).forEach(inspection -> inspection.setHome(null));

        LocalDate today = LocalDate.now(BUSINESS_ZONE);
        List<Inspection> cancelled = new ArrayList<>();
        for (Inspection inspection : inspections.findByUserEmailOrderByCreatedAtDesc(email)) {
            if ("SCHEDULED".equals(inspection.getStatus()) && !isBefore(inspection.getScheduledDate(), today)) {
                inspection.setStatus("CANCELLED");
                cancelled.add(inspection);
            }
            inspection.setUser(null);
            inspection.setHome(null);
            inspection.setNotes(null); // free text, which may hold names, phone numbers or gate codes
        }

        sessions.deleteByUser(user);
        homes.deleteAll(homes.findByUserEmail(email));
        users.delete(user);
        return Optional.of(cancelled);
    }

    /** A visit without a readable date counts as upcoming, so that the admin hears about it. */
    private static boolean isBefore(String date, LocalDate today) {
        try {
            return date != null && LocalDate.parse(date).isBefore(today);
        } catch (DateTimeParseException e) {
            return false;
        }
    }
}

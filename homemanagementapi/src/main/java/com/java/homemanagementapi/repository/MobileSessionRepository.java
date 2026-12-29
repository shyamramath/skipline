package com.java.homemanagementapi.repository;

import com.java.homemanagementapi.model.MobileSession;
import com.java.homemanagementapi.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Optional;

public interface MobileSessionRepository extends JpaRepository<MobileSession, Long> {

    Optional<MobileSession> findByTokenHash(String tokenHash);

    @Transactional
    void deleteByTokenHash(String tokenHash);

    @Transactional
    void deleteByUser(User user);

    @Transactional
    void deleteByExpiresAtBefore(Instant time);
}

package com.example.dose.repository;

import com.example.dose.entity.HabitSession;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface HabitSessionRepository extends JpaRepository<HabitSession, UUID> {

    Optional<HabitSession> findByUser_IdAndClientSessionId(UUID userId, UUID clientSessionId);

    /** Séances qui comptent, entre deux instants (bornes incluses), de la plus ancienne à la plus récente. */
    List<HabitSession> findByUser_IdAndValidTrueAndStartedAtBetweenOrderByStartedAtAsc(UUID userId, Instant from, Instant to);
}
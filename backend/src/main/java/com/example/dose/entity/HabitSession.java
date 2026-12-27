package com.example.dose.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.UUID;

/**
 * Une séance de brossage ou de fil dentaire (table habit_session du cahier des charges).
 * La séance est toujours enregistrée ; {@code valid} dit si elle compte (voir SessionRules), {@code rejectReason} pourquoi non.
 * {@code clientSessionId} est généré par le téléphone : renvoyer deux fois la même séance (synchronisation après le mode avion)
 * ne crée jamais de doublon.
 */
@Entity
@Table(name = "habit_session",
        uniqueConstraints = @UniqueConstraint(name = "uk_habit_session_client", columnNames = {"user_id", "client_session_id"}),
        indexes = @Index(name = "idx_habit_session_user_start", columnList = "user_id, started_at"))
public class HabitSession {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private AppUser user;

    @Column(name = "client_session_id", nullable = false)
    private UUID clientSessionId;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(nullable = false, length = 20)
    private HabitType type;

    @Column(name = "started_at", nullable = false)
    private Instant startedAt;

    @Column(nullable = false)
    private int durationSeconds;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(nullable = false, length = 20)
    private HabitSource source;

    @Column(nullable = false)
    private boolean valid;

    @Column(length = 20)
    private String rejectReason;

    protected HabitSession() {
    }

    public static HabitSession of(AppUser user, UUID clientSessionId, HabitType type, Instant startedAt,
                                  int durationSeconds, HabitSource source, boolean valid, String rejectReason) {
        HabitSession s = new HabitSession();
        s.user = user;
        s.clientSessionId = clientSessionId;
        s.type = type;
        s.startedAt = startedAt;
        s.durationSeconds = durationSeconds;
        s.source = source;
        s.valid = valid;
        s.rejectReason = rejectReason;
        return s;
    }

    public UUID getId() {
        return id;
    }

    public AppUser getUser() {
        return user;
    }

    public UUID getClientSessionId() {
        return clientSessionId;
    }

    public HabitType getType() {
        return type;
    }

    public Instant getStartedAt() {
        return startedAt;
    }

    public int getDurationSeconds() {
        return durationSeconds;
    }

    public HabitSource getSource() {
        return source;
    }

    public boolean isValid() {
        return valid;
    }

    public String getRejectReason() {
        return rejectReason;
    }
}
package com.example.dose.service;

import com.example.dose.dto.ContributionDto;
import com.example.dose.dto.SessionRequest;
import com.example.dose.dto.SessionResponse;
import com.example.dose.dto.TodayResponse;
import com.example.dose.entity.AccountStatus;
import com.example.dose.entity.AppUser;
import com.example.dose.entity.HabitSession;
import com.example.dose.entity.HabitType;
import com.example.dose.exception.ApiException;
import com.example.dose.habit.DoseConfig;
import com.example.dose.habit.DoseDay;
import com.example.dose.habit.HabitEvent;
import com.example.dose.habit.PlaqzorCalculator;
import com.example.dose.habit.SessionRules;
import com.example.dose.repository.AppUserRepository;
import com.example.dose.repository.HabitSessionRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/** Dose du jour (E05) : enregistre les séances et assemble l'écran « Aujourd'hui ». */
@Service
public class HabitService {

    private static final Duration MAX_CLOCK_SKEW = Duration.ofMinutes(5);
    private static final Duration MAX_SYNC_DELAY = Duration.ofDays(14);

    private final AppUserRepository users;
    private final HabitSessionRepository sessions;
    private final BaselineService baseline;
    private final DoseConfig config;
    private final Clock clock;

    public HabitService(AppUserRepository users,
                        HabitSessionRepository sessions,
                        BaselineService baseline,
                        DoseConfig config,
                        Clock clock) {
        this.users = users;
        this.sessions = sessions;
        this.baseline = baseline;
        this.config = config;
        this.clock = clock;
    }

    @Transactional
    public SessionResponse log(UUID userId, SessionRequest request) {
        AppUser user = activeUser(userId);
        Instant now = Instant.now(clock);
        if (request.startedAt().isAfter(now.plus(MAX_CLOCK_SKEW))) {
            throw new ApiException(400, "FUTURE_SESSION", "The session starts in the future");
        }
        if (request.startedAt().isBefore(now.minus(MAX_SYNC_DELAY))) {
            throw new ApiException(400, "SESSION_TOO_OLD", "The session is too old to be recorded");
        }

        // Séance déjà reçue (renvoi après une coupure) : même réponse qu'au premier envoi, rien n'est ajouté.
        var existing = sessions.findByUser_IdAndClientSessionId(userId, request.clientSessionId());
        if (existing.isPresent()) {
            return toResponse(existing.get());
        }

        ZoneId zone = ZoneId.of(user.getTimeZone());
        Instant at = request.startedAt();
        List<HabitEvent> around = events(sessions.findByUser_IdAndValidTrueAndStartedAtBetweenOrderByStartedAtAsc(
                userId, at.minus(Duration.ofDays(2)), at.plus(Duration.ofDays(2))));
        SessionRules.Decision decision = SessionRules.evaluate(config, zone, around, request.type(),
                request.source(), request.durationSeconds(), at);

        HabitSession saved = HabitSession.of(user, request.clientSessionId(), request.type(), at,
                request.durationSeconds(), request.source(), decision.counted(), decision.reason());
        try {
            sessions.saveAndFlush(saved);
        } catch (DataIntegrityViolationException e) {
            // Deux envois simultanés de la même séance : l'un des deux a gagné, le téléphone peut considérer la séance comme reçue.
            throw new ApiException(409, "DUPLICATE_SESSION", "This session was already received");
        }
        return toResponse(saved);
    }

    // Pas de @Transactional ici : baseline.latest() est transactionnelle et lève NO_SCORE (404) quand l'ado n'a pas encore
    // de score. Dans une transaction englobante, cette exception marquerait tout en « à annuler » et l'appel finirait en 500.
    // Cette méthode ne lit que des champs simples (aucun chargement différé) : elle n'a pas besoin de transaction.
    public TodayResponse today(UUID userId) {
        AppUser user = activeUser(userId);
        ZoneId zone = ZoneId.of(user.getTimeZone());
        Instant now = Instant.now(clock);
        LocalDate today = DoseDay.dayOf(now, zone, config);
        LocalDate monday = DoseDay.mondayOf(now.atZone(zone).toLocalDate());

        // Marge d'un jour de chaque côté : la nuit (00:00 à 03:00) appartient à la journée DOSE de la veille.
        Instant from = monday.atStartOfDay(zone).toInstant().minus(Duration.ofDays(1));
        Instant to = monday.plusWeeks(1).atStartOfDay(zone).toInstant().plus(Duration.ofDays(1));
        List<HabitEvent> events = events(sessions.findByUser_IdAndValidTrueAndStartedAtBetweenOrderByStartedAtAsc(userId, from, to));

        long brushesToday = events.stream()
                .filter(e -> e.type() == HabitType.BRUSHING && DoseDay.dayOf(e.at(), zone, config).equals(today)).count();
        boolean flossedToday = events.stream()
                .anyMatch(e -> e.type() == HabitType.FLOSS && DoseDay.dayOf(e.at(), zone, config).equals(today));

        List<TodayResponse.WeekDay> week = new ArrayList<>();
        for (int i = 0; i < 7; i++) {
            LocalDate day = monday.plusDays(i);
            boolean morning = events.stream().anyMatch(e -> e.type() == HabitType.BRUSHING
                    && DoseDay.dayOf(e.at(), zone, config).equals(day) && !DoseDay.isEvening(e.at(), zone, config));
            boolean evening = events.stream().anyMatch(e -> e.type() == HabitType.BRUSHING
                    && DoseDay.dayOf(e.at(), zone, config).equals(day) && DoseDay.isEvening(e.at(), zone, config));
            boolean floss = events.stream().anyMatch(e -> e.type() == HabitType.FLOSS
                    && DoseDay.dayOf(e.at(), zone, config).equals(day));
            week.add(new TodayResponse.WeekDay(day, morning, evening, floss, day.equals(today)));
        }
        boolean eveningDone = week.stream().anyMatch(d -> d.today() && d.evening());
        boolean morningDone = week.stream().anyMatch(d -> d.today() && d.morning());

        Instant since = user.getCreatedAt().atZone(ZoneId.systemDefault()).toInstant();
        PlaqzorCalculator.State boss = PlaqzorCalculator.compute(config, zone, events, since, now);

        return new TodayResponse(
                today,
                user.getTimeZone(),
                user.getBedtime(),
                new TodayResponse.MainDose(morningDone, eveningDone, (int) brushesToday, config.maxBrushesPerDay(), flossedToday),
                bonus(userId, (int) brushesToday, flossedToday),
                new TodayResponse.Plaqzor(boss.hp(), config.plaqzorMaxHp(), boss.defeated()),
                week,
                new TodayResponse.Rules(config.timerSeconds(), config.quadrantSeconds(), config.minTimerSeconds(),
                        config.brushDamage(), config.flossDamage(), config.eveningSkipHeal()));
    }

    /**
     * Tâche bonus = l'entrée modifiable qui pèse le plus au dernier score. La bibliothèque de tâches (fournie par la porteuse)
     * n'existe pas encore : seules deux tâches se vérifient automatiquement, le fil dentaire et le deuxième brossage.
     */
    private TodayResponse.Bonus bonus(UUID userId, int brushesToday, boolean flossedToday) {
        ContributionDto advice;
        try {
            advice = baseline.latest(userId).advice();
        } catch (ApiException e) {
            if (e.status() == 404) {
                return null; // pas encore de score
            }
            throw e;
        }
        if (advice == null) {
            return null;
        }
        boolean done = switch (advice.entry()) {
            case "flossing_habit" -> flossedToday;
            case "brushing_frequency" -> brushesToday >= config.maxBrushesPerDay();
            default -> false;
        };
        return new TodayResponse.Bonus(advice.entry(), advice.points(), done);
    }

    private AppUser activeUser(UUID userId) {
        AppUser user = users.findById(userId)
                .orElseThrow(() -> new ApiException(401, "INVALID_CREDENTIALS", "Unknown user"));
        if (user.getStatus() != AccountStatus.ACTIVE) {
            throw new ApiException(403, "CONSENT_PENDING", "The guardian consent is still pending");
        }
        return user;
    }

    private static List<HabitEvent> events(List<HabitSession> list) {
        return list.stream().map(s -> new HabitEvent(s.getType(), s.getStartedAt())).toList();
    }

    private static SessionResponse toResponse(HabitSession s) {
        return new SessionResponse(s.isValid(), s.getRejectReason());
    }
}
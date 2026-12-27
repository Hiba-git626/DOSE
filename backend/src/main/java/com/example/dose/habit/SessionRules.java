package com.example.dose.habit;

import com.example.dose.entity.HabitSource;
import com.example.dose.entity.HabitType;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.util.List;

/**
 * Qu'est-ce qu'une séance « comptée » (cahier des charges, F3) :
 * minuteur d'au moins 90 s, au plus 2 brossages par journée DOSE espacés d'au moins 4 heures, 1 fil par journée.
 */
public final class SessionRules {

    public static final String TOO_SHORT = "TOO_SHORT";
    public static final String DAILY_LIMIT = "DAILY_LIMIT";
    public static final String TOO_CLOSE = "TOO_CLOSE";

    private SessionRules() {
    }

    public record Decision(boolean counted, String reason) {
        static Decision ok() {
            return new Decision(true, null);
        }

        static Decision rejected(String reason) {
            return new Decision(false, reason);
        }
    }

    /**
     * @param counted séances déjà comptées de l'utilisateur, autour de l'instant testé
     *                (le téléphone peut synchroniser dans le désordre après le mode avion : on regarde des deux côtés)
     */
    public static Decision evaluate(DoseConfig config, ZoneId zone, List<HabitEvent> counted,
                                    HabitType type, HabitSource source, int durationSeconds, Instant at) {
        if (type == HabitType.BRUSHING && source == HabitSource.TIMER && durationSeconds < config.minTimerSeconds()) {
            return Decision.rejected(TOO_SHORT);
        }
        var day = DoseDay.dayOf(at, zone, config);
        long sameDay = counted.stream()
                .filter(e -> e.type() == type && DoseDay.dayOf(e.at(), zone, config).equals(day))
                .count();

        if (type == HabitType.FLOSS) {
            return sameDay >= 1 ? Decision.rejected(DAILY_LIMIT) : Decision.ok();
        }
        if (sameDay >= config.maxBrushesPerDay()) {
            return Decision.rejected(DAILY_LIMIT);
        }
        Duration minGap = Duration.ofHours(config.minHoursBetweenBrushes());
        boolean tooClose = counted.stream()
                .filter(e -> e.type() == HabitType.BRUSHING)
                .anyMatch(e -> Duration.between(e.at(), at).abs().compareTo(minGap) < 0);
        return tooClose ? Decision.rejected(TOO_CLOSE) : Decision.ok();
    }
}
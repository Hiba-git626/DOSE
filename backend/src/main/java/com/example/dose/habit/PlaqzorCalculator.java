package com.example.dose.habit;

import com.example.dose.entity.HabitType;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/**
 * PV de PLAQZOR pour la semaine en cours (cahier des charges, F6) : 100 PV chaque lundi à 00:00,
 * brossage compté -8, fil compté -6, soirée terminée sans brossage +10 (plafond 100). À 0 PV : victoire, définitive.
 * Les PV sont recalculés à partir des séances : aucune valeur à tenir à jour, donc aucun doublon possible après une synchronisation.
 */
public final class PlaqzorCalculator {

    private PlaqzorCalculator() {
    }

    public record State(int hp, boolean defeated) {
    }

    private record Step(Instant at, int delta) {
    }

    /**
     * @param counted séances comptées de l'utilisateur (n'importe quelle période : seule la semaine de {@code now} est lue)
     * @param since   création du compte : une soirée antérieure ne donne pas de +10
     */
    public static State compute(DoseConfig config, ZoneId zone, List<HabitEvent> counted, Instant since, Instant now) {
        LocalDate monday = DoseDay.mondayOf(now.atZone(zone).toLocalDate());
        Instant weekStart = monday.atStartOfDay(zone).toInstant();
        Instant weekEnd = monday.plusWeeks(1).atStartOfDay(zone).toInstant();

        List<Step> steps = new ArrayList<>();
        for (HabitEvent e : counted) {
            if (e.at().isBefore(weekStart) || !e.at().isBefore(weekEnd) || e.at().isAfter(now)) {
                continue;
            }
            steps.add(new Step(e.at(), e.type() == HabitType.BRUSHING ? -config.brushDamage() : -config.flossDamage()));
        }

        LocalDate firstDay = DoseDay.dayOf(since, zone, config);
        for (int i = 0; i < 7; i++) {
            LocalDate day = monday.plusDays(i);
            if (day.isBefore(firstDay)) {
                continue;
            }
            // La soirée de ce jour finit à 03:00 le lendemain : avant, on ne sait pas encore si elle sera brossée.
            // Celle du dimanche finit après la semaine : elle ne compte pas.
            Instant eveningEnd = DoseDay.dayStart(day.plusDays(1), zone, config);
            if (eveningEnd.isAfter(now) || !eveningEnd.isBefore(weekEnd)) {
                continue;
            }
            boolean brushedInEvening = counted.stream().anyMatch(e ->
                    e.type() == HabitType.BRUSHING
                            && DoseDay.dayOf(e.at(), zone, config).equals(day)
                            && DoseDay.isEvening(e.at(), zone, config));
            if (!brushedInEvening) {
                steps.add(new Step(eveningEnd, config.eveningSkipHeal()));
            }
        }

        steps.sort(Comparator.comparing(Step::at));
        int hp = config.plaqzorMaxHp();
        for (Step s : steps) {
            hp = Math.min(config.plaqzorMaxHp(), hp + s.delta());
            if (hp <= 0) {
                return new State(0, true);
            }
        }
        return new State(hp, false);
    }
}
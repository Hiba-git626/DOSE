package com.example.dose.habit;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;

/**
 * Calendrier DOSE. Une journée DOSE va de 03:00 à 03:00 (heure locale) ;
 * un brossage entre 18:00 et 03:00 est un brossage du soir.
 */
public final class DoseDay {

    private DoseDay() {
    }

    /** Date de la journée DOSE qui contient cet instant. 01:00 le mardi appartient encore à la journée du lundi. */
    public static LocalDate dayOf(Instant at, ZoneId zone, DoseConfig config) {
        return at.atZone(zone).minusHours(config.dayStartHour()).toLocalDate();
    }

    public static boolean isEvening(Instant at, ZoneId zone, DoseConfig config) {
        int hour = at.atZone(zone).getHour();
        return hour >= config.eveningStartHour() || hour < config.dayStartHour();
    }

    /** Instant où commence la journée DOSE de cette date (03:00 locale). */
    public static Instant dayStart(LocalDate day, ZoneId zone, DoseConfig config) {
        return day.atTime(config.dayStartHour(), 0).atZone(zone).toInstant();
    }

    /** Lundi de la semaine PLAQZOR : la semaine recommence le lundi à 00:00, heure locale. */
    public static LocalDate mondayOf(LocalDate date) {
        return date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }
}
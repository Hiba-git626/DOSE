package com.example.dose.habit;

import com.example.dose.entity.HabitType;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/** La semaine de test va du lundi 7 au dimanche 13 décembre 2026. */
class PlaqzorCalculatorTest {

    private static final ZoneId UTC = ZoneId.of("UTC");
    private static final DoseConfig CONFIG = DoseConfig.defaultV1();
    private static final Instant SINCE = Instant.parse("2026-11-01T10:00:00Z");
    private static final LocalDate MONDAY = LocalDate.of(2026, 12, 7);

    private static Instant at(int dayOffset, String hhmm) {
        return Instant.parse(MONDAY.plusDays(dayOffset) + "T" + hhmm + ":00Z");
    }

    private static HabitEvent brush(int dayOffset, String hhmm) {
        return new HabitEvent(HabitType.BRUSHING, at(dayOffset, hhmm));
    }

    private static HabitEvent floss(int dayOffset, String hhmm) {
        return new HabitEvent(HabitType.FLOSS, at(dayOffset, hhmm));
    }

    private static PlaqzorCalculator.State compute(List<HabitEvent> events, Instant now) {
        return PlaqzorCalculator.compute(CONFIG, UTC, events, SINCE, now);
    }

    @Test
    void startsTheWeekAt100() {
        var s = compute(List.of(), at(0, "07:00"));
        assertEquals(100, s.hp());
        assertFalse(s.defeated());
    }

    @Test
    void brushingCosts8AndFlossCosts6() {
        assertEquals(92, compute(List.of(brush(0, "08:00")), at(0, "09:00")).hp());
        assertEquals(86, compute(List.of(brush(0, "08:00"), floss(0, "08:05")), at(0, "09:00")).hp());
    }

    @Test
    void sessionsOfPreviousWeekAreIgnored() {
        // dimanche 6 décembre : semaine précédente
        var s = compute(List.of(brush(-1, "21:00")), at(0, "09:00"));
        assertEquals(100, s.hp());
    }

    @Test
    void twoBrushingsADayBeatPlaqzorInSevenDays() {
        List<HabitEvent> events = new ArrayList<>();
        for (int d = 0; d < 7; d++) {
            events.add(brush(d, "08:00"));
            events.add(brush(d, "21:00"));
        }
        // samedi soir : 12 brossages = 96 PV perdus
        assertEquals(4, compute(events, at(5, "23:00")).hp());
        // dimanche matin : le 13e brossage achève PLAQZOR
        var sunday = compute(events, at(6, "23:00"));
        assertEquals(0, sunday.hp());
        assertTrue(sunday.defeated());
    }

    @Test
    void oneBrushingADayCannotBeatPlaqzorEvenWithFloss() {
        List<HabitEvent> events = new ArrayList<>();
        for (int d = 0; d < 7; d++) {
            events.add(brush(d, "21:00"));
            events.add(floss(d, "21:05"));
        }
        var s = compute(events, at(6, "23:00"));
        assertEquals(2, s.hp());
        assertFalse(s.defeated());
    }

    @Test
    void anEveningWithoutBrushingGives10HpBackUpTo100() {
        // un seul brossage le matin, chaque jour : -8 le matin, +10 à la fin de la soirée (plafonné à 100)
        List<HabitEvent> events = new ArrayList<>();
        for (int d = 0; d < 7; d++) {
            events.add(brush(d, "08:00"));
        }
        assertEquals(92, compute(events, at(0, "12:00")).hp());
        assertEquals(100, compute(events, at(1, "04:00")).hp());   // lundi soir terminé (mardi 03:00)
        assertEquals(92, compute(events, at(6, "23:00")).hp());    // la soirée du dimanche ne compte pas
    }

    @Test
    void eveningIsNotCreditedBeforeItEnds() {
        List<HabitEvent> events = List.of(brush(0, "08:00"));
        assertEquals(92, compute(events, at(0, "23:00")).hp());     // lundi 23:00 : la soirée n'est pas finie
        assertEquals(92, compute(events, at(1, "02:59")).hp());     // mardi 02:59 : toujours pas
    }

    @Test
    void eveningBeforeSignUpGivesNothing() {
        Instant since = Instant.parse("2026-12-09T10:00:00Z"); // inscrite le mercredi
        var s = PlaqzorCalculator.compute(CONFIG, UTC, List.of(brush(2, "08:00")), since, at(3, "04:00"));
        // lundi et mardi ignorés ; mercredi : -8 puis +10 à la fin de la soirée => plafonné à 100
        assertEquals(100, s.hp());
    }

    @Test
    void victoryIsFinal() {
        List<HabitEvent> events = new ArrayList<>();
        // 13 brossages jusqu'à dimanche matin, puis une soirée « sans brossage » ne ressuscite pas PLAQZOR
        for (int d = 0; d < 6; d++) {
            events.add(brush(d, "08:00"));
            events.add(brush(d, "21:00"));
        }
        events.add(brush(6, "08:00"));
        var s = compute(events, at(6, "23:30"));
        assertTrue(s.defeated());
        assertEquals(0, s.hp());
    }

    @Test
    void newWeekStartsAgainAt100() {
        List<HabitEvent> events = List.of(brush(0, "08:00"), brush(0, "21:00"));
        var nextMonday = compute(events, at(7, "00:00"));
        assertEquals(100, nextMonday.hp());
    }
}
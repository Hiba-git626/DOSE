package com.example.dose.habit;

import com.example.dose.entity.HabitSource;
import com.example.dose.entity.HabitType;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.ZoneId;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class SessionRulesTest {

    private static final ZoneId UTC = ZoneId.of("UTC");
    private static final DoseConfig CONFIG = DoseConfig.defaultV1();

    private static Instant t(String hhmmOnDec8) {
        return Instant.parse("2026-12-08T" + hhmmOnDec8 + ":00Z");
    }

    private static HabitEvent brush(String time) {
        return new HabitEvent(HabitType.BRUSHING, t(time));
    }

    private static SessionRules.Decision brushing(List<HabitEvent> counted, HabitSource source, int seconds, Instant at) {
        return SessionRules.evaluate(CONFIG, UTC, counted, HabitType.BRUSHING, source, seconds, at);
    }

    @Test
    void timerSessionNeedsAtLeast90Seconds() {
        assertFalse(brushing(List.of(), HabitSource.TIMER, 89, t("21:00")).counted());
        assertEquals(SessionRules.TOO_SHORT, brushing(List.of(), HabitSource.TIMER, 89, t("21:00")).reason());
        assertTrue(brushing(List.of(), HabitSource.TIMER, 90, t("21:00")).counted());
    }

    @Test
    void manualSessionCountsWhateverTheDuration() {
        assertTrue(brushing(List.of(), HabitSource.MANUAL, 0, t("21:00")).counted());
    }

    @Test
    void atMostTwoBrushingsPerDoseDay() {
        List<HabitEvent> two = List.of(brush("08:00"), brush("20:00"));
        var third = brushing(two, HabitSource.MANUAL, 0, t("23:30"));
        assertFalse(third.counted());
        assertEquals(SessionRules.DAILY_LIMIT, third.reason());
    }

    @Test
    void brushingsMustBeAtLeastFourHoursApart() {
        List<HabitEvent> one = List.of(brush("08:00"));
        assertEquals(SessionRules.TOO_CLOSE, brushing(one, HabitSource.MANUAL, 0, t("11:59")).reason());
        assertTrue(brushing(one, HabitSource.MANUAL, 0, t("12:00")).counted());
    }

    @Test
    void gapIsCheckedOnBothSidesForOutOfOrderSync() {
        // la séance de 12:00 est déjà arrivée ; celle de 09:00 arrive après (téléphone resté hors ligne)
        List<HabitEvent> later = List.of(brush("12:00"));
        assertEquals(SessionRules.TOO_CLOSE, brushing(later, HabitSource.MANUAL, 0, t("09:00")).reason());
        assertTrue(brushing(later, HabitSource.MANUAL, 0, t("08:00")).counted());
    }

    @Test
    void aBrushingAt02hCountsForThePreviousDoseDay() {
        // 8 décembre : brossages à 08:00 et 21:00. Un brossage le 9 à 02:00 est encore dans la journée du 8 : refusé.
        List<HabitEvent> two = List.of(brush("08:00"), brush("21:00"));
        var night = brushing(two, HabitSource.MANUAL, 0, Instant.parse("2026-12-09T02:00:00Z"));
        assertEquals(SessionRules.DAILY_LIMIT, night.reason());
        // à 03:00 c'est une nouvelle journée
        assertTrue(brushing(two, HabitSource.MANUAL, 0, Instant.parse("2026-12-09T03:00:00Z")).counted());
    }

    @Test
    void flossCountsOncePerDoseDay() {
        List<HabitEvent> floss = List.of(new HabitEvent(HabitType.FLOSS, t("21:05")));
        var second = SessionRules.evaluate(CONFIG, UTC, floss, HabitType.FLOSS, HabitSource.MANUAL, 0, t("22:00"));
        assertEquals(SessionRules.DAILY_LIMIT, second.reason());
        // un brossage reste possible : les deux types ne se mélangent pas
        assertTrue(brushing(floss, HabitSource.MANUAL, 0, t("21:00")).counted());
    }
}
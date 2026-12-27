package com.example.dose.habit;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;

import static org.junit.jupiter.api.Assertions.*;

class DoseDayTest {

    private static final ZoneId UTC = ZoneId.of("UTC");
    private static final DoseConfig CONFIG = DoseConfig.defaultV1();

    @Test
    void nightBelongsToThePreviousDoseDay() {
        // mardi 8 décembre 2026
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.dayOf(Instant.parse("2026-12-08T01:00:00Z"), UTC, CONFIG));
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.dayOf(Instant.parse("2026-12-08T02:59:00Z"), UTC, CONFIG));
        assertEquals(LocalDate.of(2026, 12, 8), DoseDay.dayOf(Instant.parse("2026-12-08T03:00:00Z"), UTC, CONFIG));
    }

    @Test
    void eveningRunsFrom18hTo03h() {
        assertTrue(DoseDay.isEvening(Instant.parse("2026-12-08T18:00:00Z"), UTC, CONFIG));
        assertFalse(DoseDay.isEvening(Instant.parse("2026-12-08T17:59:00Z"), UTC, CONFIG));
        assertTrue(DoseDay.isEvening(Instant.parse("2026-12-08T02:59:00Z"), UTC, CONFIG));
        assertFalse(DoseDay.isEvening(Instant.parse("2026-12-08T03:00:00Z"), UTC, CONFIG));
    }

    @Test
    void usesTheUsersLocalTime() {
        ZoneId casablanca = ZoneId.of("+01:00"); // décalage du Maroc hors Ramadan, fixe pour ne pas dépendre des données de fuseaux du JDK
        // 02:30 UTC = 03:30 à Casablanca : déjà la journée du 8
        assertEquals(LocalDate.of(2026, 12, 8), DoseDay.dayOf(Instant.parse("2026-12-08T02:30:00Z"), casablanca, CONFIG));
        // 01:30 UTC = 02:30 à Casablanca : encore la journée du 7
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.dayOf(Instant.parse("2026-12-08T01:30:00Z"), casablanca, CONFIG));
    }

    @Test
    void weekStartsOnMonday() {
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.mondayOf(LocalDate.of(2026, 12, 7)));
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.mondayOf(LocalDate.of(2026, 12, 10)));
        assertEquals(LocalDate.of(2026, 12, 7), DoseDay.mondayOf(LocalDate.of(2026, 12, 13)));
    }
}
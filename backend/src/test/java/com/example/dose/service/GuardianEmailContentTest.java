package com.example.dose.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class GuardianEmailContentTest {

    private static final String LINK = "http://localhost:8080/guardian.html?token=abc_DEF-123&lang=fr";

    @Test
    void linkPointsToTheGuardianPageWithTokenAndLanguage() {
        assertEquals("http://localhost:8080/guardian.html?token=T0k-en_1&lang=ar",
                GuardianEmailContent.link("http://localhost:8080/", "T0k-en_1", "ar"));
    }

    @Test
    void unknownLanguageFallsBackToFrench() {
        assertTrue(GuardianEmailContent.link("https://dose.example", "t", "de").endsWith("&lang=fr"));
        assertTrue(GuardianEmailContent.link("https://dose.example", "t", null).endsWith("&lang=fr"));
    }

    @Test
    void frenchEmailContainsTheLinkInTextAndHtml() {
        var m = GuardianEmailContent.build("fr", LINK, 7);
        assertTrue(m.subject().contains("DOSE"));
        assertTrue(m.text().contains(LINK));
        assertTrue(m.html().contains("href=\"http://localhost:8080/guardian.html?token=abc_DEF-123&amp;lang=fr\""));
        assertTrue(m.text().contains("7 jours"));
        assertTrue(m.html().contains("dir=\"ltr\""));
    }

    @Test
    void arabicEmailIsRightToLeft() {
        var m = GuardianEmailContent.build("ar", LINK, 7);
        assertTrue(m.html().contains("dir=\"rtl\""));
        assertTrue(m.html().contains("lang=\"ar\""));
        assertTrue(m.text().contains(LINK));
    }

    @Test
    void englishEmailUsesSingularForOneDay() {
        var m = GuardianEmailContent.build("en", LINK, 1);
        assertTrue(m.text().contains("valid for 1 day."));
        assertTrue(m.subject().startsWith("DOSE"));
    }

    @Test
    void emailNeverContainsAChildsName() {
        // le contenu ne reçoit que la langue, le lien et la durée : aucun champ pour un pseudonyme
        var m = GuardianEmailContent.build("fr", LINK, 7);
        assertFalse(m.text().toLowerCase().contains("pseudo"));
    }

    @Test
    void htmlEscapesTheLink() {
        var m = GuardianEmailContent.build("fr", "http://x/?a=1&b=\"<2>", 7);
        assertFalse(m.html().contains("b=\"<2>"));
        assertTrue(m.html().contains("&quot;&lt;2&gt;"));
    }
}
package com.example.dose.dto;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

/**
 * Tout ce que l'écran E05 (Aujourd'hui) affiche. L'API ne renvoie que des codes et des nombres :
 * l'application écrit les textes dans la langue choisie.
 *
 * @param date  journée DOSE en cours (03:00 à 03:00, heure locale de l'ado)
 * @param bonus null tant que l'ado n'a pas de score (questionnaire pas terminé)
 */
public record TodayResponse(
        LocalDate date,
        String timeZone,
        LocalTime bedtime,
        MainDose mainDose,
        Bonus bonus,
        Plaqzor plaqzor,
        List<WeekDay> week,
        Rules rules) {

    /** Dose principale : le brossage du soir de 2 minutes avant l'heure de coucher. */
    public record MainDose(boolean morningDone, boolean eveningDone, int brushesToday, int maxBrushesPerDay,
                           boolean flossedToday) {
    }

    /** Tâche bonus : l'entrée modifiable du score qui pèse le plus, et les points qu'elle rapporte. */
    public record Bonus(String entry, int points, boolean done) {
    }

    public record Plaqzor(int hp, int maxHp, boolean defeated) {
    }

    /** Un jour de la semaine (lundi à dimanche) : brossage du matin, du soir, fil. */
    public record WeekDay(LocalDate date, boolean morning, boolean evening, boolean floss, boolean today) {
    }

    /** Valeurs lues par l'application plutôt que codées en dur (cahier des charges, section 5). */
    public record Rules(int timerSeconds, int quadrantSeconds, int minValidSeconds,
                        int brushDamage, int flossDamage, int eveningHeal) {
    }
}
package com.example.dose.habit;

/**
 * Montants et seuils de la boucle quotidienne (cahier des charges, F3 et F6).
 * Ils sont regroupés ici pour pouvoir être servis par la configuration plus tard, sans republier l'application.
 */
public record DoseConfig(
        int dayStartHour,
        int eveningStartHour,
        int timerSeconds,
        int quadrantSeconds,
        int minTimerSeconds,
        int maxBrushesPerDay,
        int minHoursBetweenBrushes,
        int plaqzorMaxHp,
        int brushDamage,
        int flossDamage,
        int eveningSkipHeal) {

    public static DoseConfig defaultV1() {
        return new DoseConfig(3, 18, 120, 30, 90, 2, 4, 100, 8, 6, 10);
    }
}
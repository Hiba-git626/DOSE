package com.example.dose.dto;

/**
 * @param counted   la séance compte pour la dose, PLAQZOR et la série
 * @param reason    si elle ne compte pas : TOO_SHORT, DAILY_LIMIT ou TOO_CLOSE (null sinon)
 */
public record SessionResponse(boolean counted, String reason) {
}
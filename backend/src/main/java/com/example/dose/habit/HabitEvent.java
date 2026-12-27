package com.example.dose.habit;

import com.example.dose.entity.HabitType;

import java.time.Instant;

/** Une séance comptée, réduite à ce que les règles utilisent. Garde la logique indépendante de la base. */
public record HabitEvent(HabitType type, Instant at) {
}
package com.example.dose.dto;

import com.example.dose.entity.HabitSource;
import com.example.dose.entity.HabitType;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.UUID;

/**
 * Une séance envoyée par le téléphone. {@code clientSessionId} est créé sur le téléphone, pour qu'un renvoi
 * (réseau coupé, synchronisation après le mode avion) ne compte jamais deux fois.
 */
public record SessionRequest(
        @NotNull UUID clientSessionId,
        @NotNull HabitType type,
        @NotNull Instant startedAt,
        @Min(0) @Max(3600) int durationSeconds,
        @NotNull HabitSource source) {
}
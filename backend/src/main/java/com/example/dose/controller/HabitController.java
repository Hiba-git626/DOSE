package com.example.dose.controller;

import com.example.dose.dto.SessionRequest;
import com.example.dose.dto.SessionResponse;
import com.example.dose.dto.TodayResponse;
import com.example.dose.service.HabitService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

/** Écran E05 (Aujourd'hui) : état de la journée et enregistrement des séances. Routes réservées au rôle TEEN. */
@RestController
@RequestMapping("/api/v1")
public class HabitController {

    private final HabitService habitService;

    public HabitController(HabitService habitService) {
        this.habitService = habitService;
    }

    @GetMapping("/me/today")
    public TodayResponse today(@AuthenticationPrincipal Jwt jwt) {
        return habitService.today(userId(jwt));
    }

    @PostMapping("/me/sessions")
    @ResponseStatus(HttpStatus.CREATED)
    public SessionResponse log(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody SessionRequest request) {
        return habitService.log(userId(jwt), request);
    }

    private static UUID userId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
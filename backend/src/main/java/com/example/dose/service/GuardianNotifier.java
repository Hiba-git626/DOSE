package com.example.dose.service;

import com.example.dose.dto.ContactType;

import java.util.UUID;

/** Sends a one-time guardian confirmation link through the configured email provider. */
public interface GuardianNotifier {

    void sendConfirmationLink(UUID userId, ContactType contactType, String token);
}

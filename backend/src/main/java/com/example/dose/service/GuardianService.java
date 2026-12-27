package com.example.dose.service;

import com.example.dose.dto.GuardianConfirmRequest;
import com.example.dose.dto.GuardianConfirmResponse;
import com.example.dose.dto.GuardianPreviewResponse;
import com.example.dose.entity.AccountStatus;
import com.example.dose.entity.AppUser;
import com.example.dose.entity.ConsentChannel;
import com.example.dose.entity.Consent;
import com.example.dose.entity.ConsentType;
import com.example.dose.entity.GuardianToken;
import com.example.dose.entity.Identity;
import com.example.dose.dto.ContactType;
import com.example.dose.exception.ApiException;
import com.example.dose.repository.AppUserRepository;
import com.example.dose.repository.ConsentRepository;
import com.example.dose.repository.GuardianTokenRepository;
import com.example.dose.repository.IdentityRepository;
import com.example.dose.security.TokenHasher;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

/** Confirmation (ou refus) du tuteur via le lien reçu. Le jeton est à usage unique et expire. */
@Service
public class GuardianService {

    private static final Duration RESEND_COOLDOWN = Duration.ofMinutes(2);

    private final GuardianTokenRepository tokens;
    private final ConsentRepository consents;
    private final AppUserRepository users;
    private final IdentityRepository identities;
    private final GuardianNotifier notifier;
    private final Clock clock;
    private final String consentTextVersion;
    private final long tokenTtlHours;

    public GuardianService(GuardianTokenRepository tokens,
                           ConsentRepository consents,
                           AppUserRepository users,
                           IdentityRepository identities,
                           GuardianNotifier notifier,
                           Clock clock,
                           @Value("${dose.consent.text-version:v1}") String consentTextVersion,
                           @Value("${dose.guardian.token-ttl-hours:168}") long tokenTtlHours) {
        this.tokens = tokens;
        this.consents = consents;
        this.users = users;
        this.identities = identities;
        this.notifier = notifier;
        this.clock = clock;
        this.consentTextVersion = consentTextVersion;
        this.tokenTtlHours = tokenTtlHours;
    }

    @Transactional
    public GuardianConfirmResponse confirm(GuardianConfirmRequest request) {
        GuardianToken token = tokens.findByTokenHash(TokenHasher.sha256Hex(request.token().trim()))
                .orElseThrow(GuardianService::invalidToken);
        LocalDateTime now = LocalDateTime.now(clock);
        if (!token.isUsable(now)) {
            throw invalidToken();
        }

        AppUser user = token.getUser();
        token.markUsed(now);
        tokens.save(token);

        Consent consent = new Consent();
        consent.setUser(user);
        consent.setType(ConsentType.GUARDIAN);
        consent.setChannel(token.getChannel());
        consent.setGranted(request.granted());
        consent.setTextVersion(consentTextVersion);
        consents.save(consent);

        if (request.granted()) {
            user.setStatus(AccountStatus.ACTIVE);
        } else {
            user.setStatus(AccountStatus.CONSENT_REFUSED);
        }
        users.save(user);
        return new GuardianConfirmResponse(user.getStatus());
    }

    @Transactional(readOnly = true)
    public GuardianPreviewResponse preview(String rawToken) {
        GuardianToken token = tokens.findByTokenHash(TokenHasher.sha256Hex(rawToken.trim()))
                .orElseThrow(GuardianService::invalidToken);
        if (!token.isUsable(LocalDateTime.now(clock))) {
            throw invalidToken();
        }
        return new GuardianPreviewResponse(token.getUser().getPseudonym());
    }

    /** Crée un nouveau lien pour le compte connecté, après délai, et révoque les liens précédents. */
    @Transactional
    public void resend(UUID userId) {
        AppUser user = users.findByIdForUpdate(userId)
                .orElseThrow(() -> new ApiException(401, "INVALID_CREDENTIALS", "Unknown user"));
        if (user.getStatus() != AccountStatus.PENDING_CONSENT) {
            throw new ApiException(409, "GUARDIAN_RESEND_NOT_AVAILABLE",
                    "A guardian confirmation is not pending");
        }

        LocalDateTime now = LocalDateTime.now(clock);
        List<GuardianToken> previous = tokens.findAllByUser_Id(userId);
        boolean cooldownActive = previous.stream()
                .map(GuardianToken::getCreatedAt)
                .filter(createdAt -> createdAt != null)
                .anyMatch(createdAt -> createdAt.isAfter(now.minus(RESEND_COOLDOWN)));
        if (cooldownActive) {
            throw new ApiException(429, "GUARDIAN_RESEND_TOO_SOON",
                    "Please wait before requesting another confirmation email");
        }

        Identity identity = identities.findByUser_Id(userId)
                .orElseThrow(() -> new ApiException(422, "GUARDIAN_EMAIL_MISSING", "Guardian email is unavailable"));
        String guardianEmail = identity.getGuardianContact();
        if (guardianEmail == null || guardianEmail.isBlank()) {
            throw new ApiException(422, "GUARDIAN_EMAIL_MISSING", "Guardian email is unavailable");
        }

        // A newly sent token invalidates any still-active link already in the guardian's mailbox.
        previous.stream().filter(token -> token.isUsable(now)).forEach(token -> token.markUsed(now));
        tokens.saveAll(previous);

        String rawToken = TokenHasher.newToken();
        GuardianToken replacement = GuardianToken.create(
                user, TokenHasher.sha256Hex(rawToken), ConsentChannel.EMAIL_LINK,
                now, now.plusHours(tokenTtlHours));
        tokens.save(replacement);
        notifier.sendConfirmationLink(userId, ContactType.EMAIL, rawToken);
    }

    private static ApiException invalidToken() {
        return new ApiException(410, "GUARDIAN_TOKEN_INVALID", "Unknown, expired or already used link");
    }
}

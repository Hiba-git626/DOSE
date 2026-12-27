package com.example.dose.service;

import com.example.dose.dto.ContactType;
import com.example.dose.entity.Identity;
import com.example.dose.repository.AppUserRepository;
import com.example.dose.repository.IdentityRepository;
import jakarta.annotation.PreDestroy;
import jakarta.mail.internet.MimeMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Primary;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Envoie au tuteur le lien de confirmation par email.
 * <p>
 * L'envoi utilise le serveur SMTP configuré par variables d'environnement. Sans configuration réelle, aucun faux envoi
 * ni jeton de confirmation n'est écrit dans la console.
 * <p>
 * L'envoi part après la validation de l'inscription et sur un autre fil : un serveur SMTP lent ne bloque pas la réponse à
 * l'application, et un email n'est jamais envoyé pour une inscription annulée. En cas d'échec, l'erreur est journalisée
 * (sans jeton ni adresse complète) et l'inscription reste valide.
 */
@Component
@Primary
public class EmailGuardianNotifier implements GuardianNotifier {

    private static final Logger log = LoggerFactory.getLogger(EmailGuardianNotifier.class);

    private final ObjectProvider<JavaMailSender> mailSender;
    private final IdentityRepository identities;
    private final AppUserRepository users;
    private final boolean enabled;
    private final String from;
    private final String linkBaseUrl;
    private final int validDays;
    private final ExecutorService executor = Executors.newFixedThreadPool(2);

    public EmailGuardianNotifier(ObjectProvider<JavaMailSender> mailSender,
                                 IdentityRepository identities,
                                 AppUserRepository users,
                                 @Value("${dose.mail.enabled:false}") boolean enabled,
                                 @Value("${dose.mail.from:}") String configuredFrom,
                                 @Value("${spring.mail.username:}") String smtpUsername,
                                 @Value("${dose.guardian.link-base-url:http://localhost:8080}") String linkBaseUrl,
                                 @Value("${dose.guardian.token-ttl-hours:168}") long tokenTtlHours) {
        this.mailSender = mailSender;
        this.identities = identities;
        this.users = users;
        this.enabled = enabled;
        this.from = configuredFrom.isBlank() ? smtpUsername : configuredFrom;
        this.linkBaseUrl = linkBaseUrl;
        this.validDays = (int) Math.max(1, (tokenTtlHours + 23) / 24);
    }

    @Override
    public void sendConfirmationLink(UUID userId, ContactType contactType, String token) {
        if (contactType != ContactType.EMAIL) {
            log.error("Confirmation tuteur non envoyée : seul le canal e-mail est activé pour le MVP.");
            return;
        }
        JavaMailSender sender = mailSender.getIfAvailable();
        if (!enabled || sender == null) {
            log.error("Email de confirmation non envoyé pour l'utilisateur {} : configurez le vrai serveur SMTP et activez DOSE_MAIL_ENABLED.", userId);
            return;
        }

        // Lecture faite maintenant, dans la transaction de l'inscription ; l'envoi se fera après sa validation.
        String to = identities.findByUser_Id(userId).map(Identity::getGuardianContact).orElse(null);
        String lang = users.findById(userId).map(u -> u.getPreferredLanguage()).orElse("fr");
        String pseudonym = users.findById(userId).map(u -> u.getPseudonym()).orElse("DOSE");
        if (to == null || to.isBlank()) {
            log.error("Aucune adresse de tuteur pour l'utilisateur {} : email non envoyé.", userId);
            return;
        }
        Runnable job = () -> send(sender, userId, to, lang, pseudonym, token);
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    executor.execute(job);
                }
            });
        } else {
            executor.execute(job);
        }
    }

    private void send(JavaMailSender sender, UUID userId, String to, String lang, String pseudonym, String token) {
        try {
            GuardianEmailContent.Message content = GuardianEmailContent.build(
                    lang, GuardianEmailContent.link(linkBaseUrl, token, lang), validDays, pseudonym);
            MimeMessage message = sender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            if (!from.isBlank()) {
                helper.setFrom(from);
            }
            helper.setTo(to);
            helper.setSubject(content.subject());
            helper.setText(content.text(), content.html());
            sender.send(message);
            log.info("Email de confirmation envoyé au tuteur de l'utilisateur {} ({}).", userId, mask(to));
        } catch (Exception e) {
            log.error("Échec d'envoi de l'email au tuteur de l'utilisateur {} ({}) : {}", userId, mask(to), e.getMessage());
        }
    }

    /** a***@domaine.com : assez pour reconnaître l'adresse, sans l'écrire en entier dans les journaux. */
    static String mask(String email) {
        int at = email.indexOf('@');
        if (at < 1) {
            return "***";
        }
        return email.charAt(0) + "***" + email.substring(at);
    }

    @PreDestroy
    void shutdown() {
        executor.shutdown();
    }
}

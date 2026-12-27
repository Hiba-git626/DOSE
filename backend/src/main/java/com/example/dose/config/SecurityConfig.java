package com.example.dose.config;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.util.Base64;
import java.util.List;

/**
 * Sécurité de l'API : sans session, jetons JWT signés HS256, routes publiques limitées à la config,
 * l'authentification, la confirmation du tuteur et sa page web (guardian.html). Les routes /me sont réservées au rôle TEEN.
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final SecretKey jwtKey;

    public SecurityConfig(@Value("${dose.security.jwt-secret}") String base64Secret) {
        String cleaned = base64Secret.trim();
        byte[] bytes;
        try {
            bytes = Base64.getDecoder().decode(cleaned); //transforme le texte de la clé en octets
        } catch (IllegalArgumentException e) {
            // Diagnostic sans révéler la clé : seulement sa longueur et le code de son dernier caractère
            // (une clé de 32 octets fait 44 caractères et finit par « = », code 61).
            int last = cleaned.isEmpty() ? -1 : cleaned.charAt(cleaned.length() - 1);
            throw new IllegalArgumentException("dose.security.jwt-secret is not valid Base64 (length=" + cleaned.length()
                    + ", last character code=" + last + ")", e);
        }
        if (bytes.length < 32)  { //refuse une clé trop courte (HS256 exige au moins 256 bits)
            throw new IllegalArgumentException("dose.security.jwt-secret must contain at least 32 bytes (Base64)");
        }
        this.jwtKey = new SecretKeySpec(bytes, "HmacSHA256"); //nom de l’algorithme de signature, pas un secret
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .cors(Customizer.withDefaults())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/guardian.html", "/guardian/**", "/api/v1/config", "/api/v1/auth/**", "/api/v1/guardian/**",
                                "/error", "/actuator/health").permitAll()
                        .requestMatchers("/api/v1/me", "/api/v1/me/**").hasRole("TEEN")
                        .anyRequest().authenticated())
                .oauth2ResourceServer(oauth -> oauth
                        .jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter()))
                        .authenticationEntryPoint((request, response, e) ->
                                writeError(response, 401, "INVALID_CREDENTIALS",
                                        "Authentication required or token expired"))
                        .accessDeniedHandler((request, response, e) ->
                                writeError(response, 403, "FORBIDDEN", "Access denied")));
        return http.build();
    }

    /**
     * CORS : autorise l'application Flutter web à appeler l'API depuis une autre origine (autre port).
     * Par défaut seul localhost est admis (développement) ; en production, indiquer le vrai domaine dans
     * dose.cors.allowed-origins. Les jetons passent dans l'en-tête Authorization, pas dans des cookies :
     * aucun identifiant de navigateur n'est partagé.
     */
    @Bean
    public CorsConfigurationSource corsConfigurationSource(
            @Value("${dose.cors.allowed-origins:http://localhost:*,http://127.0.0.1:*}") List<String> allowedOrigins) {
        CorsConfiguration cors = new CorsConfiguration();
        cors.setAllowedOriginPatterns(allowedOrigins);
        cors.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        cors.setAllowedHeaders(List.of("Authorization", "Content-Type", "Accept"));
        cors.setMaxAge(3600L);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/api/**", cors);
        return source;
    }

    @Bean
    public JwtEncoder jwtEncoder() {
        return new NimbusJwtEncoder(new ImmutableSecret<>(jwtKey));
    }

    @Bean
    public JwtDecoder jwtDecoder() {
        return NimbusJwtDecoder.withSecretKey(jwtKey).macAlgorithm(MacAlgorithm.HS256).build();
    }

    /** Lit le rôle dans la revendication « role » du jeton et en fait l'autorité ROLE_xxx. */
    private JwtAuthenticationConverter jwtAuthenticationConverter() {
        JwtGrantedAuthoritiesConverter authorities = new JwtGrantedAuthoritiesConverter();
        authorities.setAuthoritiesClaimName("role");
        authorities.setAuthorityPrefix("ROLE_");
        JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
        converter.setJwtGrantedAuthoritiesConverter(authorities);
        return converter;
    }

    private static void writeError(HttpServletResponse response, int status, String code, String message)
            throws IOException {
        response.setStatus(status);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write("{\"code\":\"" + code + "\",\"message\":\"" + message + "\",\"fields\":{}}");
    }
}

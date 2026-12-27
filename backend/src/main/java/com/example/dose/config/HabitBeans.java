package com.example.dose.config;

import com.example.dose.habit.DoseConfig;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Montants de la boucle quotidienne (dose, PLAQZOR). */
@Configuration
public class HabitBeans {

    @Bean
    public DoseConfig doseConfig() {
        return DoseConfig.defaultV1();
    }
}
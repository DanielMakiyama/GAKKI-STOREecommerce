package com.gakki.store.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

// RF0013 — liga as rotinas agendadas (@Scheduled) da aplicação. Hoje a
// única é a inativação automática de instrumentos.
@Configuration
@EnableScheduling
@EnableConfigurationProperties(CatalogoProperties.class)
public class AgendamentoConfig {
}

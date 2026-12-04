package com.gakki.store.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.math.BigDecimal;

// RF0013 — parâmetros da inativação automática, lidos de
// gakki.catalogo.inativacao-automatica no application.yml.
//
// valorLimite  — o "parâmetro predefinido no sistema" do DRS: inativa só
//                o instrumento com preço abaixo dele.
// carenciaDias — protege o recém-cadastrado, que nasce sem estoque, sem
//                venda e com preço zero até a primeira entrada de estoque.
// cron         — quando a rotina agendada roda.
@ConfigurationProperties(prefix = "gakki.catalogo.inativacao-automatica")
public record CatalogoProperties(
        BigDecimal valorLimite,
        int carenciaDias,
        String cron) {
}

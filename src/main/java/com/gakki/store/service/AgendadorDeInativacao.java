package com.gakki.store.service;

import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

// RF0013 — dispara a inativação automática no horário configurado.
//
// Fica numa classe à parte de propósito: um @Scheduled chamando um
// método @Transactional da mesma classe passaria por fora do proxy do
// Spring, e a transação não seria aberta.
@Component
@RequiredArgsConstructor
public class AgendadorDeInativacao {

    private final InativacaoAutomaticaService inativacaoAutomaticaService;

    @Scheduled(cron = "${gakki.catalogo.inativacao-automatica.cron}")
    public void executarRotinaDiaria() {
        inativacaoAutomaticaService.executar(null);
    }
}

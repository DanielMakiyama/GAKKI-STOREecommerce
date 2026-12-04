package com.gakki.store.dto.response;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

// RF0013 — resultado de uma execução da inativação automática: os
// parâmetros usados e o que foi inativado.
public record InativacaoAutomaticaResponse(
        OffsetDateTime executadaEm,
        BigDecimal valorLimite,
        int carenciaDias,
        List<InstrumentoInativado> inativados) {

    public record InstrumentoInativado(Long id, String codigo, String nome) {
    }
}

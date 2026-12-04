package com.gakki.store.dto.response;

import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;

import java.time.OffsetDateTime;

// RN0015 a RN0017 — uma linha do histórico de ativação/inativação.
public record HistoricoStatusResponse(
        Long id,
        TipoMudancaStatus tipo,
        String categoria,
        String categoriaRotulo,
        String justificativa,
        boolean automatica,
        String usuarioEmail,
        OffsetDateTime criadoEm) {
}

package com.gakki.store.dto.request;

// RF0015 — filtros da consulta administrativa de instrumentos. Todos
// opcionais e combináveis; chegam como parâmetros da URL.
public record FiltroInstrumentoRequest(
        String codigo,
        String nome,
        String codigoBarras,
        Long fabricanteId,
        Long categoriaId,
        Long grupoPrecificacaoId,
        Short anoFabricacao,
        Boolean ativo) {
}

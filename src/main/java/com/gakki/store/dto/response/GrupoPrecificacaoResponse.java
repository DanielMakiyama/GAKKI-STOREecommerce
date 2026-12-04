package com.gakki.store.dto.response;

import java.math.BigDecimal;

// RN0013 — grupo de precificação, para o select do cadastro.
public record GrupoPrecificacaoResponse(Long id, String nome, BigDecimal margemPercentual) {
}

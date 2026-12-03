package com.gakki.store.dto.response;

import java.math.BigDecimal;
import java.time.LocalDate;

// RF0051 e RF0052 — o lote registrado e o efeito dele no instrumento:
// estoque novo e valor de venda recalculado.
public record EntradaEstoqueResponse(
        Long id,
        Long instrumentoId,
        String codigoInstrumento,
        String nomeInstrumento,
        Integer quantidade,
        BigDecimal valorCusto,
        String fornecedor,
        LocalDate dataEntrada,
        Integer quantidadeEstoque,
        BigDecimal maiorCusto,
        BigDecimal margemPercentual,
        BigDecimal valorVenda) {
}

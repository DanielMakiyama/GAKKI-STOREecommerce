package com.gakki.store.dto.response;

import java.math.BigDecimal;

// Linha da listagem administrativa (RF0024).
//
// RN0027 — `ranking` é a posição do cliente pelo total gasto em compras
// efetivadas (1 = quem mais comprou). Nulo para quem ainda não comprou.
public record ClienteResumoResponse(
        Long id,
        String codigo,
        String nome,
        String email,
        String cpf,
        boolean ativo,
        Long ranking,
        BigDecimal totalGasto,
        long compras) {
}

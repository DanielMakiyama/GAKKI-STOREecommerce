package com.gakki.store.dto.response;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

/**
 * Instrumento como o painel administrativo o consome (RF0014, RF0015).
 *
 * <p>Diferente do {@link InstrumentoResponse} da vitrine: traz os ids
 * para o formulário de alteração, os inativos e o piso de preço da
 * RN0014 ({@code valorMinimo}), que é nulo enquanto não houver custo.
 */
public record InstrumentoAdminResponse(
        Long id,
        String codigo,
        String nome,
        String descricao,
        Long fabricanteId,
        String fabricante,
        Long grupoPrecificacaoId,
        String grupoPrecificacao,
        BigDecimal margemPercentual,
        List<Long> categoriaIds,
        List<String> categorias,
        Short anoFabricacao,
        String codigoBarras,
        BigDecimal pesoKg,
        BigDecimal alturaCm,
        BigDecimal larguraCm,
        BigDecimal profundidadeCm,
        BigDecimal valorVenda,
        BigDecimal maiorCusto,
        BigDecimal valorMinimo,
        Integer quantidadeEstoque,
        boolean ativo,
        OffsetDateTime criadoEm) {
}

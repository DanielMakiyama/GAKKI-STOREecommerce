package com.gakki.store.dto.response;

import java.math.BigDecimal;
import java.util.List;

// Instrumento como o catálogo o consome (RF0011).
//
// `quantidadeEstoque` é o estoque físico. `disponivel` é o que o cliente
// pode comprar agora: o estoque menos o que está reservado em carrinhos de
// outros clientes e em compras aguardando aprovação (RN0031 e RN0044).
// A vitrine deve anunciar o `disponivel`.
public record InstrumentoResponse(
        Long id,
        String codigo,
        String nome,
        String descricao,
        String fabricante,
        Short anoFabricacao,
        BigDecimal valorVenda,
        Integer quantidadeEstoque,
        Integer disponivel,
        boolean ativo,
        List<String> categorias) {
}

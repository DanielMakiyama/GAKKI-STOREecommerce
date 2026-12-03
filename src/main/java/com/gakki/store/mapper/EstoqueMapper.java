package com.gakki.store.mapper;

import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.ItemEstoque;
import com.gakki.store.dto.response.EntradaEstoqueResponse;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;

@Component
public class EstoqueMapper {

    public EntradaEstoqueResponse paraResponse(ItemEstoque lote, BigDecimal maiorCusto) {
        Instrumento instrumento = lote.getInstrumento();
        return new EntradaEstoqueResponse(
                lote.getId(),
                instrumento.getId(),
                instrumento.getCodigo(),
                instrumento.getNome(),
                lote.getQuantidade(),
                lote.getValorCusto(),
                lote.getFornecedor().getNome(),
                lote.getDataEntrada(),
                instrumento.getQuantidadeEstoque(),
                maiorCusto,
                instrumento.getGrupoPrecificacao().getMargemPercentual(),
                instrumento.getValorVenda());
    }
}

package com.gakki.store.service;

import com.gakki.store.domain.vendas.Fornecedor;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.ItemEstoque;
import com.gakki.store.dto.request.EntradaEstoqueRequest;
import com.gakki.store.dto.response.EntradaEstoqueResponse;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.mapper.EstoqueMapper;
import com.gakki.store.repository.FornecedorRepository;
import com.gakki.store.repository.InstrumentoRepository;
import com.gakki.store.repository.ItemEstoqueRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;

/*
 * Controle de estoque — entrada de lotes e cálculo do valor de venda.
 *
 *   RF0051  entrada de itens em estoque, com o instrumento já cadastrado
 *   RF0052  valor de venda = custo + percentual do grupo de precificação
 *   RN0051  com custos diferentes, todos os itens têm o mesmo valor,
 *           calculado sobre o MAIOR custo já registrado
 *   RN0050, RN0061, RN0062, RNF0064  validados no EntradaEstoqueRequest
 *
 * O estoque disponível (quantidade_estoque) cresce com a entrada e cai na
 * aprovação do pagamento (RF0053): é a mesma coluna que a RN0031 consulta.
 */
@Service
@RequiredArgsConstructor
public class EstoqueService {

    private static final BigDecimal CEM = new BigDecimal("100");

    private final InstrumentoRepository instrumentoRepository;
    private final ItemEstoqueRepository itemEstoqueRepository;
    private final FornecedorRepository fornecedorRepository;
    private final EstoqueMapper estoqueMapper;

    @Transactional
    public EntradaEstoqueResponse registrarEntrada(EntradaEstoqueRequest requisicao) {
        Instrumento instrumento = instrumentoRepository.findById(requisicao.instrumentoId())
                .orElseThrow(() -> RecursoNaoEncontradoException.instrumento(requisicao.instrumentoId()));

        ItemEstoque lote = new ItemEstoque();
        lote.setInstrumento(instrumento);
        lote.setFornecedor(fornecedor(requisicao.fornecedor()));
        lote.setQuantidade(requisicao.quantidade());
        lote.setValorCusto(requisicao.valorCusto());
        lote.setDataEntrada(requisicao.dataEntrada());
        itemEstoqueRepository.save(lote);

        instrumento.setQuantidadeEstoque(instrumento.getQuantidadeEstoque() + requisicao.quantidade());

        // RN0051 — o maior entre os lotes anteriores e este. O lote acabou
        // de ser salvo, mas a comparação explícita não depende de o flush
        // já ter acontecido antes da consulta.
        BigDecimal maiorCusto = itemEstoqueRepository.maiorCustoDoInstrumento(instrumento.getId())
                .filter(anterior -> anterior.compareTo(requisicao.valorCusto()) > 0)
                .orElse(requisicao.valorCusto());
        instrumento.setValorVenda(valorDeVenda(maiorCusto, instrumento.getGrupoPrecificacao().getMargemPercentual()));

        return estoqueMapper.paraResponse(lote, maiorCusto);
    }

    @Transactional(readOnly = true)
    public EntradaEstoqueResponse buscarEntrada(Long id) {
        ItemEstoque lote = itemEstoqueRepository.findDetalhadoById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Entrada de estoque " + id + " não encontrada."));
        BigDecimal maiorCusto = itemEstoqueRepository.maiorCustoDoInstrumento(lote.getInstrumento().getId())
                .orElse(lote.getValorCusto());
        return estoqueMapper.paraResponse(lote, maiorCusto);
    }

    // RF0052 — custo mais o percentual do grupo, em centavos arredondados
    // para cima a partir de meio centavo (HALF_UP), como em nota fiscal.
    static BigDecimal valorDeVenda(BigDecimal custo, BigDecimal margemPercentual) {
        BigDecimal fator = BigDecimal.ONE.add(margemPercentual.divide(CEM));
        return custo.multiply(fator).setScale(2, RoundingMode.HALF_UP);
    }

    // RN0050 — fornecedor pelo nome, sem diferenciar maiúsculas; o primeiro
    // lote de um fornecedor novo o cadastra.
    private Fornecedor fornecedor(String nome) {
        String limpo = nome.strip();
        return fornecedorRepository.findByNomeIgnoreCase(limpo).orElseGet(() -> {
            Fornecedor novo = new Fornecedor();
            novo.setNome(limpo);
            return fornecedorRepository.save(novo);
        });
    }
}

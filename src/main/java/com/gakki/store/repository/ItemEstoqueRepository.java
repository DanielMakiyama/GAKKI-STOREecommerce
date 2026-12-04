package com.gakki.store.repository;

import com.gakki.store.domain.vendas.ItemEstoque;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

// Lotes de entrada em estoque (RF0051, RN0050).
public interface ItemEstoqueRepository extends JpaRepository<ItemEstoque, Long> {

    // RN0051 — o maior custo já registrado do instrumento, base do valor de venda.
    @Query("SELECT max(i.valorCusto) FROM ItemEstoque i WHERE i.instrumento.id = :instrumentoId")
    Optional<BigDecimal> maiorCustoDoInstrumento(@Param("instrumentoId") Long instrumentoId);

    // RF0015 — o maior custo de cada instrumento de uma página da consulta
    // administrativa, numa consulta só (sem uma ida ao banco por linha).
    @Query("""
            SELECT i.instrumento.id AS instrumentoId, max(i.valorCusto) AS maiorCusto
            FROM ItemEstoque i
            WHERE i.instrumento.id IN :instrumentoIds
            GROUP BY i.instrumento.id
            """)
    List<MaiorCusto> maioresCustos(@Param("instrumentoIds") Collection<Long> instrumentoIds);

    interface MaiorCusto {
        Long getInstrumentoId();

        BigDecimal getMaiorCusto();
    }

    // Resposta do GET /estoque/entradas/{id}: o lote com o instrumento, o
    // grupo de preço e o fornecedor numa consulta só.
    @EntityGraph(attributePaths = {"instrumento", "instrumento.grupoPrecificacao", "fornecedor"})
    Optional<ItemEstoque> findDetalhadoById(Long id);
}

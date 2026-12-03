package com.gakki.store.repository;

import com.gakki.store.domain.vendas.ItemEstoque;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.Optional;

// Lotes de entrada em estoque (RF0051, RN0050).
public interface ItemEstoqueRepository extends JpaRepository<ItemEstoque, Long> {

    // RN0051 — o maior custo já registrado do instrumento, base do valor de venda.
    @Query("SELECT max(i.valorCusto) FROM ItemEstoque i WHERE i.instrumento.id = :instrumentoId")
    Optional<BigDecimal> maiorCustoDoInstrumento(@Param("instrumentoId") Long instrumentoId);

    // Resposta do GET /estoque/entradas/{id}: o lote com o instrumento, o
    // grupo de preço e o fornecedor numa consulta só.
    @EntityGraph(attributePaths = {"instrumento", "instrumento.grupoPrecificacao", "fornecedor"})
    Optional<ItemEstoque> findDetalhadoById(Long id);
}

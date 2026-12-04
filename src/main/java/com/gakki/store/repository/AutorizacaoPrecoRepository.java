package com.gakki.store.repository;

import com.gakki.store.domain.vendas.AutorizacaoPreco;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// RN0014 — autorizações de preço abaixo da margem.
public interface AutorizacaoPrecoRepository extends JpaRepository<AutorizacaoPreco, Long> {

    List<AutorizacaoPreco> findByInstrumentoIdOrderByCriadoEmDesc(Long instrumentoId);
}

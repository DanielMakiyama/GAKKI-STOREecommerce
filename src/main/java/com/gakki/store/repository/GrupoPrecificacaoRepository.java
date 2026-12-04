package com.gakki.store.repository;

import com.gakki.store.domain.vendas.GrupoPrecificacao;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// Grupos de margem de lucro (RN0013), tabela de domínio (RNF0013).
public interface GrupoPrecificacaoRepository extends JpaRepository<GrupoPrecificacao, Long> {

    List<GrupoPrecificacao> findByAtivoTrueOrderByNomeAsc();
}

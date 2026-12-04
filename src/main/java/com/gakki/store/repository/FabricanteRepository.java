package com.gakki.store.repository;

import com.gakki.store.domain.vendas.Fabricante;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// Fabricantes (o "autor/editora" do DRS), tabela de domínio (RNF0013).
public interface FabricanteRepository extends JpaRepository<Fabricante, Long> {

    List<Fabricante> findAllByOrderByNomeAsc();
}

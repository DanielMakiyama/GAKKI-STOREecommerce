package com.gakki.store.repository;

import com.gakki.store.domain.vendas.Fornecedor;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

// Fornecedores de lote (RN0050). Sem cadastro próprio: nasce na primeira
// entrada que o informa (find-or-create, como previsto na V6).
public interface FornecedorRepository extends JpaRepository<Fornecedor, Long> {

    Optional<Fornecedor> findByNomeIgnoreCase(String nome);
}

package com.gakki.store.repository;

import com.gakki.store.domain.vendas.HistoricoStatusInstrumento;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// RN0015 a RN0017 — histórico de ativações e inativações.
public interface HistoricoStatusInstrumentoRepository extends JpaRepository<HistoricoStatusInstrumento, Long> {

    // Lista curta por instrumento: algumas mudanças ao longo da vida dele.
    List<HistoricoStatusInstrumento> findByInstrumentoIdOrderByCriadoEmDescIdDesc(Long instrumentoId);
}

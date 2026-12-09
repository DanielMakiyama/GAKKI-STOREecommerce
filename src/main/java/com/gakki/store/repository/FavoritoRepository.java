package com.gakki.store.repository;

import com.gakki.store.domain.cliente.Favorito;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface FavoritoRepository extends JpaRepository<Favorito, Long> {

    // Do mais recente para o mais antigo; o id desempata curtidas no mesmo instante.
    List<Favorito> findByClienteIdOrderByCriadoEmDescIdDesc(Long clienteId);

    // Curtir de novo não é erro: o ON CONFLICT cobre também duas requisições
    // simultâneas, que um "existe? então insere" deixaria passar as duas.
    @Modifying
    @Query(value = """
            INSERT INTO favorito (cliente_id, instrumento_id)
            VALUES (:clienteId, :instrumentoId)
            ON CONFLICT (cliente_id, instrumento_id) DO NOTHING
            """, nativeQuery = true)
    void inserirSeNaoExistir(@Param("clienteId") Long clienteId,
                             @Param("instrumentoId") Long instrumentoId);

    // Quantas linhas saíram: 0 se o cliente nunca curtiu (descurtir também é idempotente).
    long deleteByClienteIdAndInstrumentoId(Long clienteId, Long instrumentoId);
}

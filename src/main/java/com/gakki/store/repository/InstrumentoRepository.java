package com.gakki.store.repository;

import com.gakki.store.domain.vendas.Instrumento;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;

public interface InstrumentoRepository
        extends JpaRepository<Instrumento, Long>, JpaSpecificationExecutor<Instrumento> {

    // ---------------------------------------------------------------
    // Vitrine. Só entra o que está ativo E já tem preço: um instrumento
    // recém-cadastrado (RF0011) nasce com valor zero e só ganha preço na
    // primeira entrada em estoque (RF0052). Até lá ele existe para o
    // administrador, mas não aparece na loja, no carrinho nem na IA.
    // ---------------------------------------------------------------

    @Query("SELECT i FROM Instrumento i WHERE i.id = :id AND i.ativo = true AND i.valorVenda > 0")
    Optional<Instrumento> findByIdAndAtivoTrue(@Param("id") Long id);

    @EntityGraph(attributePaths = {"fabricante", "categorias"})
    @Query(value = "SELECT i FROM Instrumento i WHERE i.ativo = true AND i.valorVenda > 0",
           countQuery = "SELECT count(i) FROM Instrumento i WHERE i.ativo = true AND i.valorVenda > 0")
    Page<Instrumento> findByAtivoTrue(Pageable paginacao);

    @EntityGraph(attributePaths = {"fabricante", "categorias"})
    @Query("SELECT i FROM Instrumento i WHERE i.id = :id AND i.ativo = true AND i.valorVenda > 0")
    Optional<Instrumento> findDetalhadoByIdAndAtivoTrue(@Param("id") Long id);

    // RNF0044 — catálogo inteiro enviado à IA. Uso interno, não é listagem
    // da API, por isso sem Pageable; o catálogo tem dezenas de itens.
    @EntityGraph(attributePaths = {"fabricante", "categorias"})
    @Query("SELECT i FROM Instrumento i WHERE i.ativo = true AND i.valorVenda > 0 ORDER BY i.nome ASC")
    List<Instrumento> findAllByAtivoTrueOrderByNomeAsc();

    // ---------------------------------------------------------------
    // Administração do catálogo (RF0011 a RF0016)
    // ---------------------------------------------------------------

    // RF0015 — consulta por qualquer combinação de campos, ativos e
    // inativos. O grafo evita uma consulta por linha para o fabricante,
    // o grupo e as categorias.
    @Override
    @EntityGraph(attributePaths = {"fabricante", "grupoPrecificacao", "categorias"})
    Page<Instrumento> findAll(Specification<Instrumento> spec, Pageable pageable);

    @EntityGraph(attributePaths = {"fabricante", "grupoPrecificacao", "categorias"})
    Optional<Instrumento> findCompletoById(Long id);

    // RNF0021 — código único no formato INST-0001.
    @Query(value = "SELECT nextval('seq_codigo_instrumento')", nativeQuery = true)
    Long proximoNumeroDeCodigo();

    // RN0011 — o código de barras identifica o instrumento.
    boolean existsByCodigoBarras(String codigoBarras);

    boolean existsByCodigoBarrasAndIdNot(String codigoBarras, Long id);

    // RF0013 — candidatos à inativação automática: ativos, sem estoque,
    // sem nenhuma venda e com preço abaixo do parâmetro. A carência
    // protege o instrumento recém-cadastrado, que também está sem estoque,
    // sem venda e com preço zero enquanto espera o primeiro lote.
    @Query("""
            SELECT i FROM Instrumento i
            WHERE i.ativo = true
              AND i.quantidadeEstoque = 0
              AND i.valorVenda < :valorLimite
              AND i.criadoEm < :cadastradoAntesDe
              AND NOT EXISTS (SELECT 1 FROM ItemPedido ip WHERE ip.instrumento = i)
            ORDER BY i.codigo
            """)
    List<Instrumento> candidatosAInativacaoAutomatica(@Param("valorLimite") BigDecimal valorLimite,
                                                      @Param("cadastradoAntesDe") OffsetDateTime cadastradoAntesDe);
}

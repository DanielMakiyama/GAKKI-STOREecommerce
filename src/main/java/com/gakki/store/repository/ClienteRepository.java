package com.gakki.store.repository;

import com.gakki.store.domain.cliente.Cliente;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface ClienteRepository
        extends JpaRepository<Cliente, Long>, JpaSpecificationExecutor<Cliente> {

    // Busca o cliente a partir do e-mail que veio no token.
    @EntityGraph(attributePaths = "usuario")
    Optional<Cliente> findByUsuarioEmail(String email);

    @EntityGraph(attributePaths = "usuario")
    Optional<Cliente> findWithUsuarioById(Long id);

    // RN0026 — CPF é único no sistema.
    boolean existsByCpf(String cpf);

    boolean existsByCpfAndIdNot(String cpf, Long id);

    // RF0024 — consulta por qualquer combinação de campos.
    @Override
    @EntityGraph(attributePaths = "usuario")
    Page<Cliente> findAll(Specification<Cliente> spec, Pageable pageable);

    /**
     * RN0027 — ranking numérico pelo perfil de compra.
     *
     * <p>A posição é calculada sobre todos os clientes que já compraram,
     * pelo total gasto em compras efetivadas (aprovadas, em transporte ou
     * entregues — o mesmo critério da análise de vendas, RN0074), com o
     * número de compras como desempate. Só depois se filtram os clientes
     * da página: a posição de um cliente não pode depender de quem mais
     * apareceu na consulta.
     *
     * <p>Calculado na consulta, e não guardado numa coluna: o ranking muda
     * a cada compra aprovada de qualquer cliente, e uma coluna ficaria
     * desatualizada para todos os outros.
     */
    @Query(value = """
            SELECT r.cliente_id AS "clienteId",
                   r.total_gasto AS "totalGasto",
                   r.compras AS "compras",
                   r.posicao AS "posicao"
            FROM (
                SELECT p.cliente_id,
                       SUM(p.valor_total) AS total_gasto,
                       COUNT(*) AS compras,
                       RANK() OVER (ORDER BY SUM(p.valor_total) DESC, COUNT(*) DESC) AS posicao
                FROM pedido p
                WHERE p.status IN ('APROVADA', 'EM_TRANSPORTE', 'ENTREGUE')
                GROUP BY p.cliente_id
            ) r
            WHERE r.cliente_id IN (:clienteIds)
            """, nativeQuery = true)
    List<RankingCliente> rankingDosClientes(@Param("clienteIds") Collection<Long> clienteIds);

    interface RankingCliente {
        Long getClienteId();

        BigDecimal getTotalGasto();

        Long getCompras();

        Long getPosicao();
    }

    // RNF0035 — código único de cliente.
    @Query(value = "SELECT nextval('seq_codigo_cliente')", nativeQuery = true)
    Long proximoNumeroDeCodigo();
}

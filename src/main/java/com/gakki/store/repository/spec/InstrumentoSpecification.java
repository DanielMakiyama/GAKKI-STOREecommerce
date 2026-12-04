package com.gakki.store.repository.spec;

import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.dto.request.FiltroInstrumentoRequest;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import org.springframework.data.jpa.domain.Specification;

import java.util.ArrayList;
import java.util.List;

/**
 * Filtros da consulta administrativa de instrumentos (RF0015).
 *
 * <p>Mesma ideia da {@link ClienteSpecification}: "todos os campos
 * utilizados para identificação do livro podem ser utilizados como
 * filtro, tanto de forma combinada como de forma isolada". O WHERE só
 * leva o que veio preenchido.
 */
public final class InstrumentoSpecification {

    private InstrumentoSpecification() {
    }

    public static Specification<Instrumento> comFiltros(FiltroInstrumentoRequest filtro) {
        List<Specification<Instrumento>> filtros = new ArrayList<>();

        if (preenchido(filtro.codigo())) {
            filtros.add((root, query, cb) ->
                    cb.equal(cb.upper(root.get("codigo")), filtro.codigo().trim().toUpperCase()));
        }
        if (preenchido(filtro.nome())) {
            // lower() dos dois lados casa com o índice ix_instrumento_nome.
            filtros.add((root, query, cb) ->
                    cb.like(cb.lower(root.get("nome")), "%" + filtro.nome().trim().toLowerCase() + "%"));
        }
        if (preenchido(filtro.codigoBarras())) {
            filtros.add((root, query, cb) ->
                    cb.equal(root.get("codigoBarras"), filtro.codigoBarras().replaceAll("\\D", "")));
        }
        if (filtro.fabricanteId() != null) {
            filtros.add((root, query, cb) -> cb.equal(root.get("fabricante").get("id"), filtro.fabricanteId()));
        }
        if (filtro.grupoPrecificacaoId() != null) {
            filtros.add((root, query, cb) ->
                    cb.equal(root.get("grupoPrecificacao").get("id"), filtro.grupoPrecificacaoId()));
        }
        if (filtro.anoFabricacao() != null) {
            filtros.add((root, query, cb) -> cb.equal(root.get("anoFabricacao"), filtro.anoFabricacao()));
        }
        if (filtro.ativo() != null) {
            filtros.add((root, query, cb) -> cb.equal(root.get("ativo"), filtro.ativo()));
        }
        if (filtro.categoriaId() != null) {
            filtros.add(naCategoria(filtro.categoriaId()));
        }

        return Specification.allOf(filtros);
    }

    // Subconsulta, e não join: um join com a N:N repetiria a linha do
    // instrumento por categoria e brigaria com o fetch das categorias que
    // a listagem já faz.
    private static Specification<Instrumento> naCategoria(Long categoriaId) {
        return (root, query, cb) -> {
            Subquery<Long> comCategoria = query.subquery(Long.class);
            Root<Instrumento> outro = comCategoria.from(Instrumento.class);
            comCategoria.select(outro.get("id"))
                    .where(cb.equal(outro.join("categorias").get("id"), categoriaId));
            return root.get("id").in(comCategoria);
        };
    }

    private static boolean preenchido(String valor) {
        return valor != null && !valor.isBlank();
    }
}

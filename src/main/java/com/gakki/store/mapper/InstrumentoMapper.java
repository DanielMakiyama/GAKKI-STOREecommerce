package com.gakki.store.mapper;

import com.gakki.store.domain.vendas.Categoria;
import com.gakki.store.domain.vendas.Fabricante;
import com.gakki.store.domain.vendas.GrupoPrecificacao;
import com.gakki.store.domain.vendas.HistoricoStatusInstrumento;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.enums.CategoriaAtivacao;
import com.gakki.store.domain.vendas.enums.CategoriaInativacao;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import com.gakki.store.dto.response.FabricanteResponse;
import com.gakki.store.dto.response.GrupoPrecificacaoResponse;
import com.gakki.store.dto.response.HistoricoStatusResponse;
import com.gakki.store.dto.response.InstrumentoAdminResponse;
import com.gakki.store.dto.response.InstrumentoResponse;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Comparator;
import java.util.List;

@Component
public class InstrumentoMapper {

    public InstrumentoResponse paraResponse(Instrumento instrumento, int disponivel) {
        return new InstrumentoResponse(
                instrumento.getId(),
                instrumento.getCodigo(),
                instrumento.getNome(),
                instrumento.getDescricao(),
                instrumento.getFabricante().getNome(),
                instrumento.getAnoFabricacao(),
                instrumento.getValorVenda(),
                instrumento.getQuantidadeEstoque(),
                disponivel,
                instrumento.isAtivo(),
                nomesDasCategorias(instrumento));
    }

    // RF0014 e RF0015 — `maiorCusto` e `valorMinimo` são nulos enquanto o
    // instrumento não teve nenhuma entrada em estoque.
    public InstrumentoAdminResponse paraAdminResponse(Instrumento instrumento,
                                                      BigDecimal maiorCusto,
                                                      BigDecimal valorMinimo) {
        List<Categoria> categorias = instrumento.getCategorias().stream()
                .sorted(Comparator.comparing(Categoria::getNome))
                .toList();
        GrupoPrecificacao grupo = instrumento.getGrupoPrecificacao();

        return new InstrumentoAdminResponse(
                instrumento.getId(),
                instrumento.getCodigo(),
                instrumento.getNome(),
                instrumento.getDescricao(),
                instrumento.getFabricante().getId(),
                instrumento.getFabricante().getNome(),
                grupo.getId(),
                grupo.getNome(),
                grupo.getMargemPercentual(),
                categorias.stream().map(Categoria::getId).toList(),
                categorias.stream().map(Categoria::getNome).toList(),
                instrumento.getAnoFabricacao(),
                instrumento.getCodigoBarras(),
                instrumento.getPesoKg(),
                instrumento.getAlturaCm(),
                instrumento.getLarguraCm(),
                instrumento.getProfundidadeCm(),
                instrumento.getValorVenda(),
                maiorCusto,
                valorMinimo,
                instrumento.getQuantidadeEstoque(),
                instrumento.isAtivo(),
                instrumento.getCriadoEm());
    }

    public HistoricoStatusResponse paraHistorico(HistoricoStatusInstrumento historico) {
        return new HistoricoStatusResponse(
                historico.getId(),
                historico.getTipo(),
                historico.getCategoria(),
                rotuloDaCategoria(historico.getTipo(), historico.getCategoria()),
                historico.getJustificativa(),
                historico.isAutomatica(),
                historico.getUsuarioEmail(),
                historico.getCriadoEm());
    }

    public FabricanteResponse paraFabricanteResponse(Fabricante fabricante) {
        return new FabricanteResponse(fabricante.getId(), fabricante.getNome());
    }

    public GrupoPrecificacaoResponse paraGrupoResponse(GrupoPrecificacao grupo) {
        return new GrupoPrecificacaoResponse(grupo.getId(), grupo.getNome(), grupo.getMargemPercentual());
    }

    private List<String> nomesDasCategorias(Instrumento instrumento) {
        return instrumento.getCategorias().stream()
                .map(Categoria::getNome)
                .sorted(Comparator.naturalOrder())
                .toList();
    }

    private String rotuloDaCategoria(TipoMudancaStatus tipo, String categoria) {
        try {
            return tipo == TipoMudancaStatus.INATIVACAO
                    ? CategoriaInativacao.valueOf(categoria).getRotulo()
                    : CategoriaAtivacao.valueOf(categoria).getRotulo();
        } catch (IllegalArgumentException e) {
            return categoria;
        }
    }
}

package com.gakki.store.service;

import com.gakki.store.config.CatalogoProperties;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.enums.CategoriaInativacao;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import com.gakki.store.dto.response.InativacaoAutomaticaResponse;
import com.gakki.store.repository.InstrumentoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Locale;

/**
 * RF0013 — inativação automática de instrumentos.
 *
 * <p>"O sistema deve inativar livros sem estoque e que não possuem venda
 * com valor inferior a parâmetro predefinido no sistema." Os três
 * critérios valem juntos: estoque zero, nenhuma venda registrada e
 * preço abaixo de {@code gakki.catalogo.inativacao-automatica.valor-limite}.
 * A carência em dias protege o recém-cadastrado.
 *
 * <p>RN0016 — toda inativação daqui é categorizada como FORA_DE_MERCADO
 * e marcada como automática no histórico.
 *
 * <p>Roda pela rotina agendada ({@link AgendadorDeInativacao}) e pelo
 * botão do painel do administrador; as duas entradas chamam
 * {@link #executar(String)}.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class InativacaoAutomaticaService {

    private static final Locale PT_BR = Locale.of("pt", "BR");

    private final InstrumentoRepository instrumentoRepository;
    private final CadastroInstrumentoService cadastroInstrumentoService;
    private final CatalogoProperties propriedades;

    /**
     * @param usuarioEmail quem disparou pelo painel; {@code null} quando foi
     *                     a rotina agendada.
     */
    @Transactional
    public InativacaoAutomaticaResponse executar(String usuarioEmail) {
        OffsetDateTime agora = OffsetDateTime.now();
        BigDecimal valorLimite = propriedades.valorLimite();
        int carenciaDias = propriedades.carenciaDias();

        List<Instrumento> candidatos = instrumentoRepository.candidatosAInativacaoAutomatica(
                valorLimite, agora.minusDays(carenciaDias));

        List<InativacaoAutomaticaResponse.InstrumentoInativado> inativados = candidatos.stream()
                .map(instrumento -> inativar(instrumento, valorLimite, usuarioEmail))
                .toList();

        if (!inativados.isEmpty()) {
            log.info("Inativação automática (RF0013): {} instrumento(s) — {}", inativados.size(),
                    inativados.stream().map(InativacaoAutomaticaResponse.InstrumentoInativado::codigo).toList());
        }
        return new InativacaoAutomaticaResponse(agora, valorLimite, carenciaDias, inativados);
    }

    private InativacaoAutomaticaResponse.InstrumentoInativado inativar(Instrumento instrumento,
                                                                       BigDecimal valorLimite,
                                                                       String usuarioEmail) {
        instrumento.setAtivo(false);
        cadastroInstrumentoService.registrarHistorico(
                instrumento,
                TipoMudancaStatus.INATIVACAO,
                CategoriaInativacao.FORA_DE_MERCADO.name(),
                ("Inativação automática: sem estoque, sem vendas e valor de %s abaixo do parâmetro de %s.")
                        .formatted(moeda(instrumento.getValorVenda()), moeda(valorLimite)),
                true,
                usuarioEmail);

        return new InativacaoAutomaticaResponse.InstrumentoInativado(
                instrumento.getId(), instrumento.getCodigo(), instrumento.getNome());
    }

    private static String moeda(BigDecimal valor) {
        return String.format(PT_BR, "R$ %,.2f", valor);
    }
}

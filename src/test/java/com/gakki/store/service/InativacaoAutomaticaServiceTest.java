package com.gakki.store.service;

import com.gakki.store.config.CatalogoProperties;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import com.gakki.store.dto.response.InativacaoAutomaticaResponse;
import com.gakki.store.repository.InstrumentoRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

// RF0013 e RN0016 — inativação automática, isolada do banco com Mockito.
@ExtendWith(MockitoExtension.class)
@DisplayName("RF0013/RN0016 — inativação automática de instrumentos")
class InativacaoAutomaticaServiceTest {

    private static final BigDecimal LIMITE = new BigDecimal("100.00");

    @Mock
    private InstrumentoRepository instrumentoRepository;
    @Mock
    private CadastroInstrumentoService cadastroInstrumentoService;

    private InativacaoAutomaticaService service;

    @BeforeEach
    void parametrosPadrao() {
        service = new InativacaoAutomaticaService(instrumentoRepository, cadastroInstrumentoService,
                new CatalogoProperties(LIMITE, 30, "0 0 3 * * *"));
    }

    @Test
    @DisplayName("Inativa cada candidato como FORA_DE_MERCADO, marcado como automático")
    void inativaComoForaDeMercado() {
        Instrumento afinador = instrumento(35L, "INST-0035", "Afinador Snark SN-5 (modelo 2019)", "45.00");
        when(instrumentoRepository.candidatosAInativacaoAutomatica(eq(LIMITE), any())).thenReturn(List.of(afinador));

        InativacaoAutomaticaResponse resposta = service.executar("admin@gakkistore.com");

        assertFalse(afinador.isAtivo());
        ArgumentCaptor<String> justificativa = ArgumentCaptor.forClass(String.class);
        verify(cadastroInstrumentoService).registrarHistorico(eq(afinador), eq(TipoMudancaStatus.INATIVACAO),
                eq("FORA_DE_MERCADO"), justificativa.capture(), eq(true), eq("admin@gakkistore.com"));
        assertTrue(justificativa.getValue().contains("R$ 45,00"), justificativa.getValue());
        assertTrue(justificativa.getValue().contains("R$ 100,00"), justificativa.getValue());

        assertEquals(List.of("INST-0035"),
                resposta.inativados().stream().map(InativacaoAutomaticaResponse.InstrumentoInativado::codigo).toList());
        assertEquals(LIMITE, resposta.valorLimite());
        assertEquals(30, resposta.carenciaDias());
    }

    @Test
    @DisplayName("A carência de 30 dias vai para a consulta dos candidatos")
    void carenciaNaConsulta() {
        when(instrumentoRepository.candidatosAInativacaoAutomatica(eq(LIMITE), any())).thenReturn(List.of());

        service.executar(null);

        ArgumentCaptor<OffsetDateTime> corte = ArgumentCaptor.forClass(OffsetDateTime.class);
        verify(instrumentoRepository).candidatosAInativacaoAutomatica(eq(LIMITE), corte.capture());
        long dias = Duration.between(corte.getValue(), OffsetDateTime.now()).toDays();
        assertEquals(30, dias);
    }

    @Test
    @DisplayName("Sem candidatos, nada é inativado nem registrado")
    void semCandidatos() {
        when(instrumentoRepository.candidatosAInativacaoAutomatica(eq(LIMITE), any())).thenReturn(List.of());

        InativacaoAutomaticaResponse resposta = service.executar(null);

        assertTrue(resposta.inativados().isEmpty());
        verify(cadastroInstrumentoService, never())
                .registrarHistorico(any(), any(), anyString(), anyString(), anyBoolean(), any());
    }

    private static Instrumento instrumento(Long id, String codigo, String nome, String valor) {
        Instrumento instrumento = new Instrumento();
        instrumento.setId(id);
        instrumento.setCodigo(codigo);
        instrumento.setNome(nome);
        instrumento.setValorVenda(new BigDecimal(valor));
        instrumento.setQuantidadeEstoque(0);
        instrumento.setAtivo(true);
        return instrumento;
    }
}

package com.gakki.store.service;

import com.gakki.store.domain.vendas.Fornecedor;
import com.gakki.store.domain.vendas.GrupoPrecificacao;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.dto.request.EntradaEstoqueRequest;
import com.gakki.store.dto.response.EntradaEstoqueResponse;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.mapper.EstoqueMapper;
import com.gakki.store.repository.FornecedorRepository;
import com.gakki.store.repository.InstrumentoRepository;
import com.gakki.store.repository.ItemEstoqueRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

// RF0052 e RN0051 — o cálculo do valor de venda, isolado do banco com
// Mockito: os repositórios devolvem o que cada caso precisa.
@ExtendWith(MockitoExtension.class)
@DisplayName("RF0052/RN0051 — cálculo do valor de venda na entrada de estoque")
class EstoqueServiceTest {

    @Mock
    private InstrumentoRepository instrumentoRepository;
    @Mock
    private ItemEstoqueRepository itemEstoqueRepository;
    @Mock
    private FornecedorRepository fornecedorRepository;
    @Spy
    private EstoqueMapper estoqueMapper = new EstoqueMapper();
    @InjectMocks
    private EstoqueService estoqueService;

    private Instrumento pedal;

    @BeforeEach
    void pedalComMargemDeQuarentaPorCento() {
        GrupoPrecificacao padrao = new GrupoPrecificacao();
        padrao.setNome("Padrão 40%");
        padrao.setMargemPercentual(new BigDecimal("40.00"));

        pedal = new Instrumento();
        pedal.setId(3L);
        pedal.setCodigo("INST-0003");
        pedal.setNome("Pedal Boss DS-1 Distortion");
        pedal.setGrupoPrecificacao(padrao);
        pedal.setValorVenda(new BigDecimal("700.00"));
        pedal.setQuantidadeEstoque(8);
    }

    @Test
    @DisplayName("Valor de venda = custo + percentual do grupo, arredondado em centavos")
    void valorDeVendaPelaMargemDoGrupo() {
        BigDecimal quarenta = new BigDecimal("40.00");
        assertEquals(new BigDecimal("700.00"), EstoqueService.valorDeVenda(new BigDecimal("500.00"), quarenta));
        assertEquals(new BigDecimal("770.00"), EstoqueService.valorDeVenda(new BigDecimal("550.00"), quarenta));
        // 333,33 × 1,40 = 466,662 → R$ 466,66
        assertEquals(new BigDecimal("466.66"), EstoqueService.valorDeVenda(new BigDecimal("333.33"), quarenta));
    }

    @Test
    @DisplayName("Lote mais caro que os anteriores sobe o preço e soma ao estoque")
    void loteMaisCaroSobeOPreco() {
        prepararPedalComMaiorCustoAnterior("500.00");

        EntradaEstoqueResponse entrada = estoqueService.registrarEntrada(lote(3, "550.00"));

        assertEquals(new BigDecimal("770.00"), entrada.valorVenda(), "550 × 1,40");
        assertEquals(11, entrada.quantidadeEstoque(), "8 + 3");
        assertEquals(new BigDecimal("550.00"), entrada.maiorCusto());
    }

    @Test
    @DisplayName("Lote mais barato não baixa o preço: vale o maior custo já registrado (RN0051)")
    void loteMaisBaratoMantemOPreco() {
        prepararPedalComMaiorCustoAnterior("600.00");

        EntradaEstoqueResponse entrada = estoqueService.registrarEntrada(lote(5, "450.00"));

        assertEquals(new BigDecimal("840.00"), entrada.valorVenda(), "600 × 1,40, e não 450 × 1,40");
        assertEquals(13, entrada.quantidadeEstoque(), "8 + 5");
    }

    @Test
    @DisplayName("Fornecedor novo é cadastrado na primeira entrada (RN0050)")
    void fornecedorNovoECadastrado() {
        prepararPedalComMaiorCustoAnterior("500.00");

        EntradaEstoqueResponse entrada = estoqueService.registrarEntrada(lote(1, "500.00"));

        verify(fornecedorRepository).save(any(Fornecedor.class));
        assertEquals("Distribuidora Teste", entrada.fornecedor(), "nome sem os espaços das pontas");
    }

    @Test
    @DisplayName("Instrumento inexistente não grava lote")
    void instrumentoInexistente() {
        when(instrumentoRepository.findById(99L)).thenReturn(Optional.empty());

        EntradaEstoqueRequest requisicao = new EntradaEstoqueRequest(
                99L, 1, new BigDecimal("10.00"), "Distribuidora Teste", LocalDate.now());

        assertThrows(RecursoNaoEncontradoException.class, () -> estoqueService.registrarEntrada(requisicao));
        verify(itemEstoqueRepository, never()).save(any());
    }

    private void prepararPedalComMaiorCustoAnterior(String custo) {
        when(instrumentoRepository.findById(3L)).thenReturn(Optional.of(pedal));
        when(fornecedorRepository.findByNomeIgnoreCase("Distribuidora Teste")).thenReturn(Optional.empty());
        when(fornecedorRepository.save(any(Fornecedor.class))).thenAnswer(chamada -> chamada.getArgument(0));
        when(itemEstoqueRepository.maiorCustoDoInstrumento(3L)).thenReturn(Optional.of(new BigDecimal(custo)));
    }

    private static EntradaEstoqueRequest lote(int quantidade, String custo) {
        return new EntradaEstoqueRequest(3L, quantidade, new BigDecimal(custo), "  Distribuidora Teste  ",
                LocalDate.now());
    }
}

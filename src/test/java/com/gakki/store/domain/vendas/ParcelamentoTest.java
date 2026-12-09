package com.gakki.store.domain.vendas;

import com.gakki.store.exception.RegraDeNegocioException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

// Parcelamento no cartão: sem juros, de 1 a 10 parcelas, parcela de ao menos
// R$ 10,00. Regra pura, sem banco e sem Spring.
@DisplayName("Parcelamento no cartão de crédito")
class ParcelamentoTest {

    @Test
    @DisplayName("à vista passa sem conferir parcela mínima: a RN0035 permite cartão abaixo de R$ 10,00 com cupom")
    void aVistaNaoTemParcelaMinima() {
        assertDoesNotThrow(() -> Parcelamento.validar(new BigDecimal("5.00"), 1));
    }

    @Test
    @DisplayName("a parcela de exatamente R$ 10,00 é aceita: o limite é inclusivo")
    void parcelaDeDezReaisExatosPassa() {
        assertDoesNotThrow(() -> Parcelamento.validar(new BigDecimal("100.00"), 10));
        assertDoesNotThrow(() -> Parcelamento.validar(new BigDecimal("30.00"), 3));
    }

    @Test
    @DisplayName("um centavo a menos que o mínimo por parcela é recusado")
    void parcelaAbaixoDoMinimoERecusada() {
        RegraDeNegocioException erro = assertThrows(RegraDeNegocioException.class,
                () -> Parcelamento.validar(new BigDecimal("99.99"), 10));
        assertTrue(erro.getMessage().contains("R$ 10,00"));

        assertThrows(RegraDeNegocioException.class,
                () -> Parcelamento.validar(new BigDecimal("29.99"), 3));
    }

    @Test
    @DisplayName("compra pequena não parcela: R$ 15,00 não pode ser dividido em 2x")
    void valorPequenoNaoParcela() {
        assertThrows(RegraDeNegocioException.class,
                () -> Parcelamento.validar(new BigDecimal("15.00"), 2));
    }

    @Test
    @DisplayName("o número de parcelas fica entre 1 e 10")
    void quantidadeDeParcelasFora() {
        assertThrows(RegraDeNegocioException.class, () -> Parcelamento.validar(new BigDecimal("500.00"), 0));
        assertThrows(RegraDeNegocioException.class, () -> Parcelamento.validar(new BigDecimal("500.00"), 11));
        assertDoesNotThrow(() -> Parcelamento.validar(new BigDecimal("500.00"), 10));
    }
}

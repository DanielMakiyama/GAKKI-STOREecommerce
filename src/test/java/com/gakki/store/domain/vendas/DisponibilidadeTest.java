package com.gakki.store.domain.vendas;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

// A conta que o carrinho e a vitrine compartilham (RN0031 e RN0044): sem
// banco e sem Spring.
@DisplayName("Disponibilidade para compra")
class DisponibilidadeTest {

    @Test
    @DisplayName("sem nada reservado, o disponível é o estoque inteiro")
    void semReservasEoEstoque() {
        assertEquals(2, Disponibilidade.calcular(true, 2, 0, 0));
    }

    @Test
    @DisplayName("desconta carrinhos de outros clientes e compras aguardando aprovação")
    void descontaAsDuasReservas() {
        assertEquals(1, Disponibilidade.calcular(true, 5, 3, 1));
    }

    @Test
    @DisplayName("o caso do Ampeg: 2 em estoque, ambas em compras aguardando aprovação, nenhuma disponível")
    void estoqueTodoReservadoNaoTemDisponivel() {
        assertEquals(0, Disponibilidade.calcular(true, 2, 0, 2));
        assertEquals(0, Disponibilidade.calcular(true, 2, 2, 0));
        assertEquals(0, Disponibilidade.calcular(true, 2, 1, 1));
    }

    @Test
    @DisplayName("instrumento inativo conta como esgotado, mesmo com estoque físico")
    void inativoNaoTemDisponivel() {
        assertEquals(0, Disponibilidade.calcular(false, 10, 0, 0));
    }

    @Test
    @DisplayName("reservas acima do estoque dão negativo na conta, mas a vitrine nunca mostra menos que zero")
    void vitrineNaoMostraNegativo() {
        int conta = Disponibilidade.calcular(true, 1, 2, 1);

        assertEquals(-2, conta);
        assertEquals(0, Disponibilidade.paraExibir(conta));
        assertEquals(3, Disponibilidade.paraExibir(3));
    }
}

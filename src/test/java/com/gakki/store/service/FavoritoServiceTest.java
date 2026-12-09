package com.gakki.store.service;

import com.gakki.store.domain.cliente.Cliente;
import com.gakki.store.domain.cliente.Favorito;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.repository.ClienteRepository;
import com.gakki.store.repository.FavoritoRepository;
import com.gakki.store.repository.InstrumentoRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

// Favoritos da conta: cada cliente enxerga e altera só os seus. Repositórios
// simulados com Mockito, sem banco.
@ExtendWith(MockitoExtension.class)
@DisplayName("Favoritos do cliente")
class FavoritoServiceTest {

    private static final String EMAIL = "cliente@gakkistore.com";
    private static final Long CLIENTE_ID = 7L;
    private static final Long INSTRUMENTO_ID = 22L;

    @Mock
    private FavoritoRepository favoritoRepository;
    @Mock
    private ClienteRepository clienteRepository;
    @Mock
    private InstrumentoRepository instrumentoRepository;
    @InjectMocks
    private FavoritoService favoritoService;

    private Cliente cliente;

    @BeforeEach
    void umClienteCadastrado() {
        cliente = new Cliente();
        cliente.setId(CLIENTE_ID);
    }

    @Test
    @DisplayName("lista os ids na ordem em que o repositório devolve (mais recente primeiro)")
    void listaOsIdsDaConta() {
        when(clienteRepository.findByUsuarioEmail(EMAIL)).thenReturn(Optional.of(cliente));
        when(favoritoRepository.findByClienteIdOrderByCriadoEmDescIdDesc(CLIENTE_ID))
                .thenReturn(List.of(favorito(5L), favorito(22L), favorito(1L)));

        assertEquals(List.of(5L, 22L, 1L), favoritoService.listar(EMAIL).instrumentoIds());
    }

    @Test
    @DisplayName("curtir um instrumento à venda grava o par cliente/instrumento")
    void curtirGravaOPar() {
        when(clienteRepository.findByUsuarioEmail(EMAIL)).thenReturn(Optional.of(cliente));
        when(instrumentoRepository.findByIdAndAtivoTrue(INSTRUMENTO_ID))
                .thenReturn(Optional.of(new Instrumento()));

        favoritoService.favoritar(EMAIL, INSTRUMENTO_ID);

        verify(favoritoRepository).inserirSeNaoExistir(CLIENTE_ID, INSTRUMENTO_ID);
    }

    @Test
    @DisplayName("instrumento inexistente ou fora de venda não pode ser curtido: 404 e nada é gravado")
    void instrumentoForaDaVitrineNaoEntra() {
        when(clienteRepository.findByUsuarioEmail(EMAIL)).thenReturn(Optional.of(cliente));
        when(instrumentoRepository.findByIdAndAtivoTrue(INSTRUMENTO_ID)).thenReturn(Optional.empty());

        assertThrows(RecursoNaoEncontradoException.class,
                () -> favoritoService.favoritar(EMAIL, INSTRUMENTO_ID));

        verify(favoritoRepository, never()).inserirSeNaoExistir(anyLong(), anyLong());
    }

    @Test
    @DisplayName("descurtir remove só o par deste cliente, sem conferir se o instrumento ainda está à venda")
    void descurtirRemoveOParDoCliente() {
        when(clienteRepository.findByUsuarioEmail(EMAIL)).thenReturn(Optional.of(cliente));

        favoritoService.desfavoritar(EMAIL, INSTRUMENTO_ID);

        verify(favoritoRepository).deleteByClienteIdAndInstrumentoId(CLIENTE_ID, INSTRUMENTO_ID);
        verifyNoInteractions(instrumentoRepository);
    }

    @Test
    @DisplayName("usuário sem cadastro de cliente (administrador) não tem favoritos: 404")
    void semCadastroDeClienteNaoTemFavoritos() {
        when(clienteRepository.findByUsuarioEmail("admin@gakkistore.com")).thenReturn(Optional.empty());

        assertThrows(RecursoNaoEncontradoException.class,
                () -> favoritoService.listar("admin@gakkistore.com"));

        verifyNoInteractions(favoritoRepository);
    }

    private Favorito favorito(Long instrumentoId) {
        Favorito favorito = new Favorito();
        favorito.setClienteId(CLIENTE_ID);
        favorito.setInstrumentoId(instrumentoId);
        return favorito;
    }
}

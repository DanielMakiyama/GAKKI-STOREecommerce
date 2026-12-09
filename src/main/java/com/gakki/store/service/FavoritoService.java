package com.gakki.store.service;

import com.gakki.store.domain.cliente.Favorito;
import com.gakki.store.dto.response.FavoritosResponse;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.repository.ClienteRepository;
import com.gakki.store.repository.FavoritoRepository;
import com.gakki.store.repository.InstrumentoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// Favoritos do cliente autenticado: a lista é da conta, não do navegador.

@Service
@RequiredArgsConstructor
public class FavoritoService {

    private final FavoritoRepository favoritoRepository;
    private final ClienteRepository clienteRepository;
    private final InstrumentoRepository instrumentoRepository;

    @Transactional(readOnly = true)
    public FavoritosResponse listar(String email) {
        Long clienteId = clienteDoEmail(email);

        return new FavoritosResponse(
                favoritoRepository.findByClienteIdOrderByCriadoEmDescIdDesc(clienteId).stream()
                        .map(Favorito::getInstrumentoId)
                        .toList());
    }

    // Idempotente: curtir o que já está curtido não muda nada e não dá erro.
    // Só entra o que a vitrine mostra (ativo e com preço); o resto é 404,
    // como no GET /instrumentos/{id}.
    @Transactional
    public void favoritar(String email, Long instrumentoId) {
        Long clienteId = clienteDoEmail(email);

        instrumentoRepository.findByIdAndAtivoTrue(instrumentoId)
                .orElseThrow(() -> RecursoNaoEncontradoException.instrumento(instrumentoId));

        favoritoRepository.inserirSeNaoExistir(clienteId, instrumentoId);
    }

    // Idempotente também. Não confere se o instrumento ainda está à venda: um
    // instrumento inativado depois de curtido precisa poder ser tirado da lista.
    @Transactional
    public void desfavoritar(String email, Long instrumentoId) {
        favoritoRepository.deleteByClienteIdAndInstrumentoId(clienteDoEmail(email), instrumentoId);
    }

    private Long clienteDoEmail(String email) {
        return clienteRepository.findByUsuarioEmail(email)
                .orElseThrow(() -> new RecursoNaoEncontradoException(
                        "Nenhum cadastro de cliente associado a este usuário."))
                .getId();
    }
}

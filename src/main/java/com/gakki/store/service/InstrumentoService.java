package com.gakki.store.service;

import com.gakki.store.dto.response.InstrumentoResponse;
import com.gakki.store.dto.response.PaginaResponse;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.mapper.InstrumentoMapper;
import com.gakki.store.repository.InstrumentoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// Vitrine do catálogo, somente leitura e só com instrumentos ativos e com
// preço. A manutenção do catálogo (RF0011 a RF0016) está no
// CadastroInstrumentoService.

@Service
@RequiredArgsConstructor
public class InstrumentoService {

    private final InstrumentoRepository instrumentoRepository;
    private final InstrumentoMapper instrumentoMapper;

    @Transactional(readOnly = true)
    public PaginaResponse<InstrumentoResponse> listar(Pageable paginacao) {
        return PaginaResponse.de(
                instrumentoRepository.findByAtivoTrue(paginacao)
                        .map(instrumentoMapper::paraResponse));
    }

    @Transactional(readOnly = true)
    public InstrumentoResponse buscarPorId(Long id) {
        return instrumentoRepository.findDetalhadoByIdAndAtivoTrue(id)
                .map(instrumentoMapper::paraResponse)
                .orElseThrow(() -> RecursoNaoEncontradoException.instrumento(id));
    }
}

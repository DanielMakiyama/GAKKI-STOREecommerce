package com.gakki.store.service;

import com.gakki.store.domain.cliente.Cliente;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.dto.response.InstrumentoResponse;
import com.gakki.store.dto.response.PaginaResponse;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.mapper.InstrumentoMapper;
import com.gakki.store.repository.ClienteRepository;
import com.gakki.store.repository.InstrumentoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

// Vitrine do catálogo, somente leitura e só com instrumentos ativos e com
// preço. A manutenção do catálogo (RF0011 a RF0016) está no
// CadastroInstrumentoService.
//
// Cada instrumento sai com o `disponivel` (RN0031 e RN0044), calculado para
// quem está olhando: o carrinho do próprio cliente não desconta dele. O
// e-mail vem do token, quando há um; visitante e administrador (que não têm
// carrinho) recebem o disponível "de fora", com todos os carrinhos contando.

@Service
@RequiredArgsConstructor
public class InstrumentoService {

    private final InstrumentoRepository instrumentoRepository;
    private final ClienteRepository clienteRepository;
    private final CarrinhoService carrinhoService;
    private final InstrumentoMapper instrumentoMapper;

    @Transactional(readOnly = true)
    public PaginaResponse<InstrumentoResponse> listar(Pageable paginacao, String emailDoCliente) {
        Page<Instrumento> pagina = instrumentoRepository.findByAtivoTrue(paginacao);

        Map<Long, Integer> disponiveis = carrinhoService.disponiveisPara(
                pagina.getContent(), idDoCliente(emailDoCliente));

        return PaginaResponse.de(
                pagina.map(instrumento ->
                        instrumentoMapper.paraResponse(instrumento, disponiveis.get(instrumento.getId()))));
    }

    @Transactional(readOnly = true)
    public InstrumentoResponse buscarPorId(Long id, String emailDoCliente) {
        Instrumento instrumento = instrumentoRepository.findDetalhadoByIdAndAtivoTrue(id)
                .orElseThrow(() -> RecursoNaoEncontradoException.instrumento(id));

        int disponivel = carrinhoService
                .disponiveisPara(List.of(instrumento), idDoCliente(emailDoCliente))
                .get(instrumento.getId());

        return instrumentoMapper.paraResponse(instrumento, disponivel);
    }

    private Long idDoCliente(String email) {
        if (email == null) {
            return null;
        }
        return clienteRepository.findByUsuarioEmail(email).map(Cliente::getId).orElse(null);
    }
}
